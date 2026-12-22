# Architecture

## Current Scope

The current system is a containerized internship application tracker deployed as a persistent service on the ARM64 Raspberry Pi `cato`. Its monitoring stack covers host, container, and application metrics, including backup telemetry for cato, the NAS, and Proxmox.

The browser-facing application is a React and TypeScript frontend served by Nginx. Frontend API requests are reverse proxied to the FastAPI backend through the internal Docker Compose network. Application data is stored persistently in PostgreSQL and remains available when the application and database containers are restarted or recreated.

The current architecture includes:

- React and TypeScript for the browser-facing frontend
- Vite for frontend development and production builds
- Nginx for serving the production frontend
- Nginx reverse proxying `/api/*` requests to FastAPI
- Docker-internal frontend-to-backend communication
- FastAPI for the HTTP API
- Pydantic for API validation
- A repository abstraction for data access
- SQLAlchemy for database access
- PostgreSQL for persistent storage
- Psycopg as the PostgreSQL driver
- Alembic for database schema migrations
- Dependency injection for repository and database-session management
- Docker for the frontend and FastAPI application images
- Docker Compose for application orchestration and networking
- Container health checks and startup dependencies
- An unprivileged Nginx runtime for the frontend container
- Automated unit, API, repository, PostgreSQL integration, and container smoke tests
- ARM64 Raspberry Pi deployment
- Deployment-specific host network bindings
- Docker restart policies for long-running services
- GitHub Actions continuous integration
- GitHub-hosted validation runners
- Ephemeral Tailscale connectivity for deployment
- Automated Raspberry Pi deployment over OpenSSH
- Exact-commit deployment verification
- Automated post-deployment migration, backend, and frontend validation
- Prometheus metrics collection and time-series storage
- FastAPI application metrics through `/metrics`
- node_exporter for Raspberry Pi host metrics
- cAdvisor for Docker container metrics
- Grafana for monitoring visualization
- Persistent Prometheus and Grafana storage
- Version-controlled Prometheus and Grafana configuration
- File-provisioned Grafana dashboards
- Native Prometheus recording and alerting rules for NAS monitoring
- Monitoring deployment through the existing Docker Compose and CI/CD workflow

Centralized logging, distributed tracing, application authentication, and Kubernetes are outside the current platform architecture. NAS backup execution and recovery are managed separately in the infrastructure repository.

## Components

### Frontend Application

The browser-facing application is implemented with React and TypeScript and is located in the `frontend` directory.

Vite is used for local frontend development and production builds.

The frontend provides:

- An overview of internship applications
- Application status counts
- Status-based filtering
- Application creation
- Application editing
- Application deletion with confirmation
- Conditional rejection-reason input and display for rejected applications
- An analytics dashboard with CSS-only visualizations and readable labels/counts
- Analytics refresh after successful create, update, and delete operations
- German-only presentation with German status/rejection-reason labels and date/month formatting
- Loading, empty, and API-error states

German display labels are separate from the unchanged, language-neutral API/domain values.

The frontend communicates with FastAPI through relative `/api/*` requests instead of depending directly on a backend host address.

During local development, the Vite development server proxies `/api/*` requests to the configured backend target.

In production, the compiled frontend is served by Nginx. Nginx:

- Serves the static frontend assets
- Provides fallback routing for the single-page application
- Proxies `/api/*` requests to the FastAPI `backend` service
- Uses Docker's internal DNS to resolve `backend`
- Communicates with FastAPI over the Docker Compose network
- Runs as the unprivileged `nginx` user

The production request path is:

```text
Browser
   |
   | HTTP :8080
   v
Frontend / Nginx
   |
   | /api/*
   | Docker Compose network
   v
FastAPI backend
```

The browser does not need direct access to the FastAPI container. On the Raspberry Pi deployment, normal application traffic enters through the frontend service while FastAPI remains bound to the host loopback interface.

### FastAPI Application

The FastAPI application is defined in `main.py` and acts as the application API behind the frontend:

- Exposing HTTP endpoints
- Receiving production application requests proxied by the frontend Nginx service
- Receiving and validating request data
- Calling the application repository
- Converting repository results into HTTP responses
- Returning HTTP `404` errors for unknown applications
- Generating OpenAPI and Swagger documentation

The API currently exposes:

- `GET /health`
- `POST /applications`
- `GET /applications`
- `GET /applications/{application_id}`
- `PUT /applications/{application_id}`
- `DELETE /applications/{application_id}`
- `GET /analytics/applications`
- `GET /metrics`

The backend API paths remain unchanged internally. In normal production browser use, Nginx exposes these application endpoints through the frontend `/api/*` path and removes the `/api` prefix before forwarding the request to FastAPI.

For example:

```text
Browser request:
GET /api/applications

Nginx forwards:
GET /applications

FastAPI handles:
GET /applications
```

The `/metrics` endpoint exposes Prometheus-compatible application metrics.

Metrics include request counts, HTTP status classes, request duration histograms, and Python process metrics.

The `/health` and `/metrics` handlers are excluded from HTTP request statistics so Docker health checks and Prometheus scraping do not pollute application traffic metrics.

The HTTP layer does not directly contain SQL or database-specific logic.

### Application Analytics

`GET /analytics/applications` returns a read-only summary of the current stored dataset. The browser-facing path is `/api/analytics/applications` through the existing proxy. The endpoint accepts no parameters and returns HTTP `200`, including when there are no applications.

The response uses the Pydantic `ApplicationAnalytics` model, with
`MonthlyApplicationCount` entries for the monthly series:

```json
{
  "total_applications": 7,
  "current_status_counts": {
    "applied": 2,
    "interview": 1,
    "rejected": 3,
    "offer": 1
  },
  "rejection_reason_counts": {
    "no_reason_provided": 1,
    "position_filled": 1,
    "experience_or_qualifications": 0,
    "location": 0,
    "language": 0,
    "salary_or_conditions": 0,
    "timing": 0,
    "other": 0
  },
  "rejected_without_recorded_reason": 1,
  "applications_by_month": [
    { "month": "2026-07", "count": 3 },
    { "month": "2026-08", "count": 4 }
  ]
}
```

- `total_applications` counts all currently stored applications.
- `current_status_counts` includes every application status, including zeros. Each application contributes only to its current status.
- `rejection_reason_counts` includes every explicit rejection reason, including zeros, for currently rejected applications.
- `rejected_without_recorded_reason` counts only currently rejected applications whose reason is `None` / SQL `NULL`. Explicit `no_reason_provided` remains a separate recorded reason. The sum of explicit reason counts and this count equals the current rejected count.
- `applications_by_month` groups all applications by the year and month of `application_date`, formatted as `YYYY-MM`. Only months containing records are included, sorted chronologically ascending. Future dates are included as stored. Monthly counts and status counts each sum to `total_applications`.

For an empty dataset, all counts are zero, all status and reason keys remain present, and `applications_by_month` is empty.

The tracker does not store historical status events. These counts do not measure past interviews, responses, conversions, or elapsed response times. Editing dates, statuses, or reasons, and deleting applications, can change subsequent summaries, including counts for earlier months.

The route calls the existing repository's `list_all()` once and passes its result to the pure `calculate_application_analytics()` function in `analytics.py`. Aggregation runs in Python over validated applications, keeping the same semantics for both repositories. This is appropriate for the small personal tracker and requires no SQL aggregation, schema changes, or stored analytics data.

### API Models

The API models are defined in `models.py` using Pydantic.

`ApplicationCreate` represents data supplied by an API client.

`Application` extends the application data with the system-generated application ID.

The optional, nullable `rejection_reason` field accepts the supported `RejectionReason` values: `no_reason_provided`, `position_filled`, `experience_or_qualifications`, `location`, `language`, `salary_or_conditions`, `timing`, and `other`. Pydantic validation permits a non-null reason only when status is `rejected`. See the [Domain Model](domain-model.md#rejection-reason) for the distinction between null and an explicitly recorded reason.

The models validate:

- Required company names
- Allowed application statuses
- Dates
- Email addresses
- URLs
- Optional text fields
- The maximum notes lenght

The available application statuses are:

- `applied`
- `interview`
- `rejected`
- `offer`

The models represent the API contract and are kept separate from the SQLAlchemy database model.

### Repository Contract

The repository contract is defined in `repository.py`.

The FastAPI endpoints depend on this contract instead of depending directly on PostgreSQL or SQLAlchemy.

The repository defines operations for:

- Creating applications
- Listing applications
- Retrieving an application
- Updating an application
- Deleting an application

This keeps HTTP behavior separate from storage behavior.

Two repository implementations are currently used:

- `InMemoryApplicationRepository`
- `SqlAlchemyApplicationRepository`

### In-Memory Repository

The in-memory repository is retained for fast and isolated API tests.

Applications are stored in a Python dictionary while the repository instance exists.

It is not used as the application's persistent production storage.

Keeping this implementation allows API endpoint behavior to be tested without requiring PostgreSQL for every test.

### SQLAlchemy Repository

The PostgreSQL-backed repository is implemented in `sqlalchemy_repository.py`

`SqlAlchemyApplicationRepository` uses a SQLAlchemy `Session` to perform application CRUD operations.

It is responsible for:

- Converting API models into database records
- Creating database records
- Querying applications
- Updating records
- Deleting records
- Committing successful changes
- Rolling back failed database transactions
- Converting database records back into API models

The repository does not contain HTTP-specific behavior.

For example, an unknown application returns `None` or `False`. The FastAPI layer converts those results into HTTP `404` responses.

### Database Model

The database model is defined in `database_models.py`.

`ApplicationRecord` maps the `applications` PostgreSQL table using SQLAlchemy ORM.

The database model is separate from the Pydantic API models.

This separation allows the API contract and database representation to evolve independently.

### Database Configuration

Database configuration is defined in `config.py`.

`Settings` supports either a complete `DATABASE_URL` or individual PostgreSQL configuration values:

- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `POSTGRES_DB`
- `DATABASE_HOST`
- `DATABASE_PORT`

When a complete `DATABASE_URL` is not supplied, the application constructs the PostgreSQL connection URL using SQLAlchemy's `URL.create()`.

Database credentials are therefore not hard-coded into the application source code.

A local or deployment-specific `.env` file can provide configuration, while `.env.example` documents the expected variables without storing real credentials in Git.

### Database Engine and Sessions

Database engine and session creation are defined in `database.py`.

SQLAlchemy provides:

- The database engine
- Connection management
- Session creation

The engine is configured with connection health checking using `pool_pre_ping`.

Sessions are created with a shared session factory.

### Dependency Injection

Database dependencies are defined in `dependencies.py`.

The dependency chain is:

```text
Settings
   |
   v
SQLAlchemy Engine
   |
   v
Session Factory
   |
   v
Database Session
   |
   v
SqlAlchemyApplicationRepository
   |
   v
FastAPI Endpoint
```

FastAPI creates a database session for a request and closes it after the request has finished.

The production application receives `SqlAlchemyApplicationRepository`.

During isolated API tests, FastAPI's dependency override mechanism replaces the production repository with a fresh `InMemoryApplicationRepository`.

### Containerized Runtime Architecture

The application runtime is orchestrated with Docker Compose.

The normal application stack contains four services:

- `postgres` - persistent PostgreSQL database
- `migrate` - one-shot Alembic migration service
- `backend` - FastAPI application
- `frontend` - React application served by Nginx

A separate `postgres_test` service is available through the `test` Compose profile for isolated PostgreSQL integration testing.

An optional `monitoring` Compose profile adds six long-running monitoring services:

- `prometheus` - metrics collection, local time-series storage, and rule evaluation
- `alertmanager` - grouped email notifications for Prometheus alerts
- `blackbox_exporter` - AdGuard Home DNS probes and the Jellyfin HTTP health probe
- `node_exporter` - Raspberry Pi host metrics
- `cadvisor` - Docker container resource metrics
- `grafana` - dashboards and visualization

On the Raspberry Pi, `COMPOSE_PROFILES=monitoring` is configured in the deployment-specific `.env`, so the existing deployment workflow automatically includes the monitoring services.

The Docker VM and NAS exporters are external scrape targets. Their services are managed outside this Compose project.

The normal startup sequence is:

```text
PostgreSQL container
        |
        | health check succeeds
        v
Migration container
        |
        | alembic upgrade head
        | exits successfully
        v
FastAPI container
        |
        | health check succeeds
        v
Frontend / Nginx container
        |
        | health check succeeds
        v
Application ready
```

The migration service is built from the same Dockerfile and application source as the FastAPI service, but overrides the image's default command to execute Alembic.

The backend does not start unless the migration service completes successfully.

The frontend depends on the backend becoming healthy before it starts.

Docker Compose provides explicit internal networks and DNS-based service discovery between services that share a network.

The main internal service communication paths are:

```text
frontend -> backend:8000
backend  -> postgres:5432
migrate  -> postgres:5432
```

The frontend Nginx service reaches FastAPI through the `app` Compose network using the service name `backend`.

The backend and migration services use the Docker Compose service name `postgres` to reach PostgreSQL.

Inside a container, `localhost` refers to that same container and cannot be used to reach another Compose service.

For host-side development, PostgreSQL is available through:

```text
127.0.0.1:5432
```

The FastAPI container publishes port `8000` through the configurable `BACKEND_BIND_ADDRESS`.

The default backend host binding is:

```text
127.0.0.1:8000
```

The frontend container listens on port `8080` and publishes that port through the configurable `FRONTEND_BIND_ADDRESS`.

The default frontend host binding is:

```text
127.0.0.1:8080
```

On the Raspberry Pi deployment, the bindings are configured as:

```text
frontend   <raspberry-pi-lan-ip>:8080
backend    127.0.0.1:8000
postgres   127.0.0.1:5432
```

The frontend is therefore the normal trusted-LAN application entry point, while FastAPI and PostgreSQL are not directly exposed to other LAN devices.

The frontend container runs Nginx as an unprivileged user and listens on the unprivileged container port `8080`.

Service health is checked at multiple layers:

- PostgreSQL uses `pg_isready`
- FastAPI checks `/health` inside the backend container
- The frontend checks `/api/health` through Nginx, which also verifies that the reverse proxy can reach FastAPI

### Raspberry Pi Deployment Architecture

The homelab deployment runs the Docker Compose stack on an ARM64 Raspberry Pi running Ubuntu Server.

The frontend is the normal application entry point for trusted devices on the local network.

The deployed request path is:

```text
Trusted LAN Client
        |
        | HTTP :8080
        v
Raspberry Pi
        |
        v
Frontend / Nginx container
        |
        | /api/*
        | Docker Compose network
        v
FastAPI backend container
        |
        | postgres:5432
        | Docker Compose network
        v
PostgreSQL container
        |
        v
postgres_data named volume
```

The frontend is published through the Raspberry Pi's trusted LAN address on port `8080`.

The backend is published only on the Raspberry Pi loopback interface:

```text
127.0.0.1:8000
```

PostgreSQL is also published only on the Raspberry Pi loopback interface:

```text
127.0.0.1:5432
```

LAN clients therefore interact with the application through the frontend and cannot directly connect to FastAPI or PostgreSQL.

Nginx forwards frontend `/api/*` requests to the FastAPI `backend` service through the internal Docker Compose network.

The backend and migration services communicate with PostgreSQL through the `data` Compose network using:

```text
postgres:5432
```

Deployment-specific credentials and host bindings are stored in an untracked `.env` file on the Raspberry Pi.

The long-running frontend, backend, PostgreSQL, and monitoring services use Docker restart policies so they recover automatically when Docker starts after a normal Raspberry Pi reboot.

PostgreSQL application data is stored in the persistent `postgres_data` named volume and survives container recreation and Raspberry Pi restarts.

Automatic frontend, backend, PostgreSQL, and monitoring recovery after a Raspberry Pi reboot has been verified.

### Network Security and Private Remote Access

The Raspberry Pi deployment uses layered network controls rather than relying on a single security mechanism.

The host network boundaries are:

```text
Public Internet
    |
    | no router port forwarding
    v
Home Router / NAT
    |
    +---------------- Trusted LAN ----------------+
    |                                             |
    | HTTP :8080                                  | HTTP :3000
    v                                             v
Frontend                                      Grafana

Trusted remote device
    |
    | encrypted Tailscale connection
    | HTTPS :443
    v
Tailscale Serve
    |
    | host loopback
    | 127.0.0.1:8081
    v
Frontend / Nginx
```

The frontend has two intentional host entry points on the Raspberry Pi:

```text
192.168.188.170:8080 -> frontend:8080
127.0.0.1:8081       -> frontend:8080
```

The LAN binding provides normal trusted-home-network access.

The loopback binding is not directly accessible from other machines and exists as the local reverse-proxy target for Tailscale Serve.

Tailscale Serve provides private HTTPS access through the tailnet. Tailscale Funnel is not enabled, and the application is not exposed publicly to the Internet.

The backend, PostgreSQL, and Prometheus remain bound to Raspberry Pi loopback addresses:

```text
127.0.0.1:8000 -> FastAPI
127.0.0.1:5432 -> PostgreSQL
127.0.0.1:9090 -> Prometheus
```

Docker Compose uses explicit network segmentation:

```text
app:
frontend <-> backend

data:
backend <-> postgres
migrate <-> postgres

monitoring:
backend
prometheus
grafana
node_exporter
cadvisor

test:
postgres_test
```

Services are grouped onto explicit Docker networks according to their runtime roles. This reduces unnecessary cross-domain connectivity, including direct frontend access to PostgreSQL and Prometheus.

Prometheus on cato reaches the restricted NAS exporter at `192.168.188.11:9100` over the LAN as a scrape client. The NAS exporter is outside the cato Compose monitoring network. The NAS-side access policy is maintained in [homelab-infrastructure](https://github.com/alessandro-arg/homelab-infrastructure).

The Raspberry Pi host uses UFW with:

- Deny-by-default incoming traffic
- Outgoing traffic allowed
- SSH allowed from the trusted home LAN
- Traffic arriving through `tailscale0` allowed
- UDP port `41641` allowed for Tailscale direct connectivity

Docker-published ports continue to be controlled primarily through explicit host bindings and Docker's own firewall/NAT rules.

OpenSSH is hardened with:

- Public-key authentication enabled
- Password authentication disabled
- Root SSH login disabled

Manual administration from the Fedora development machine uses a dedicated SSH key.

At home, normal SSH administration uses the Raspberry Pi LAN address.

Away from home, administrative SSH can travel through Tailscale while still using normal OpenSSH key authentication.

Tailscale authorization uses least-privilege grants:

- Trusted personal tailnet members may reach the private frontend on TCP port `443`
- The Fedora development machine may reach Raspberry Pi SSH on TCP port `22`
- Ephemeral GitHub Actions nodes tagged `tag:github-actions` may reach Raspberry Pi SSH on TCP port `22`
- Broad unrestricted tailnet access is not retained

The FRITZ!Box does not contain application port-forwarding rules or an exposed-host configuration for the Raspberry Pi.

#### Network Security Verification and Troubleshooting

Useful Raspberry Pi checks:

```bash
# Inspect host listeners
sudo ss -tulpn

# Inspect firewall policy
sudo ufw status verbose

# Inspect Docker-published ports
docker compose ps

# Inspect Compose networks
docker network ls
docker network inspect homelab-platform_app
docker network inspect homelab-platform_data
docker network inspect homelab-platform_monitoring

# Verify effective SSH hardening
sudo sshd -T | grep -E \
  'passwordauthentication|pubkeyauthentication|permitrootlogin'

# Verify Tailscale state
tailscale status
sudo tailscale serve status
```

Expected Raspberry Pi application bindings include:

```text
192.168.188.170:8080  frontend LAN access
127.0.0.1:8081        Tailscale Serve frontend target
127.0.0.1:8000        FastAPI
127.0.0.1:5432        PostgreSQL
127.0.0.1:9090        Prometheus
192.168.188.170:3000  Grafana LAN access
127.0.0.1:13000       Grafana loopback target for Tailscale Serve
```

From a trusted LAN client:

```bash
curl http://192.168.188.170:8080/api/health
```

should succeed, while direct LAN access to FastAPI and PostgreSQL should fail:

```bash
curl --connect-timeout 3 http://192.168.188.170:8000/health
nc -zv -w3 192.168.188.170 5432
```

For private remote access, with Tailscale connected:

```bash
curl https://cato.tail20b02c.ts.net/api/health
```

should succeed.

With Tailscale disconnected, the private `.ts.net` application endpoint should not be reachable.

If private access fails:

1. Verify the client is connected to Tailscale.
2. Verify `cato` appears online in `tailscale status`.
3. Verify `tailscale ping cato` succeeds.
4. Verify `sudo tailscale serve status` still proxies to `http://127.0.0.1:8081`.
5. Verify `curl http://127.0.0.1:8081/api/health` succeeds directly on the Raspberry Pi.
6. Verify the relevant Tailscale grant allows the client to reach `cato` on the required port.

### CI/CD Architecture

Pull requests and pushes to `main` are validated using GitHub-hosted runners.

The validation pipeline contains four independent jobs:

- Fast Python tests
- PostgreSQL integration testing
- Frontend validation
- Docker Compose, Prometheus, and container smoke validation

Frontend validation installs the frontend dependencies, runs Oxlint, and verifies that the production Vite build succeeds.

Container validation checks Compose with and without the monitoring profile, checks deployment script syntax, and runs `promtool check config`, `promtool check rules`, and `promtool test rules`. The Ubuntu runner mounts the complete Prometheus configuration directory read-only into `prom/prometheus:v3.13.1` with networking disabled. The rule tests use synthetic samples. Network-isolated checks also validate Blackbox Exporter configuration and the Alertmanager example.

The same job runs the application stack smoke test to verify the backend, frontend, migration, health checks, and reverse-proxy path. The [local validation commands](../README.md#monitoring-validation) cover Compose, Prometheus, and Blackbox Exporter checks, including the disposable SELinux mounts used on Fedora.

Pull requests never receive deployment access.

Deployment occurs only for successful pushes to `main`.

The deployment path is:

```text
GitHub main
    |
    | push
    v
GitHub Actions
    |
    | validation succeeds (including Compose and Prometheus checks)
    v
Ephemeral Tailscale node
    |
    | TCP 22
    v
OpenSSH on Raspberry Pi
    |
    v
/opt/homelab-platform
    |
    | exact commit verification
    v
Docker Compose
    |
    +--> Alembic migration
    |
    +--> PostgreSQL
    |
    +--> FastAPI backend
    |
    +--> Frontend / Nginx
    |
    +--> Monitoring services (recreate and check Blackbox Exporter, check Alertmanager, restart and check Prometheus)
```

The GitHub-hosted deployment runner authenticates to Tailscale using OpenID Connect workload identity rather than requiring a persistent self-hosted GitHub runner on the Raspberry Pi.

SSH uses a dedicated deployment key and strict host-key verification.

The deployment script refuses to continue when:

- the Raspberry Pi checkout is not on `main`
- the checkout contains local changes
- `origin/main` does not match the GitHub commit being deployed
- the Git history cannot be fast-forwarded
- monitoring is enabled and Alertmanager configuration, password-file access, or readiness fails
- monitoring is enabled and Blackbox Exporter recreation or its own readiness check fails
- Prometheus is running after Compose starts the services and fails the restart or readiness check
- Alembic migration fails
- the backend does not become healthy
- backend API validation fails
- the frontend does not become healthy
- the frontend application is not reachable
- proxied `/api/health` or `/api/applications` validation fails

The deployed frontend and backend therefore use the same application path that was validated before deployment.

After the application and monitoring step succeeds, the same deployment job runs `scripts/deploy-dns-02.sh` as a separate step over SSH. It rechecks the clean `main` checkout and expected commit before deploying the independent DNS Compose project. Application and DNS outcomes are reported separately; a failure in either step fails the workflow. Deployment job concurrency prevents overlapping production deployments.

Deployment-specific credentials and host bindings remain stored in the Raspberry Pi's untracked `.env` file.

The PostgreSQL named volume is not removed during automated deployment, so application data is preserved across deployments.

### Monitoring Architecture

The Raspberry Pi `cato` runs the central monitoring stack with Prometheus v3.13.1 and Grafana 13.1.1. The NAS and Proxmox integrations collect system and backup telemetry from native Node Exporter v1.9.0 on `nas-01` and `pve-01`.

The metrics flow is:

```text
nas-01: publisher -> textfile -> Node Exporter ───────────┐
pve-01: backup events -> textfiles -> Node Exporter ──────┤
vm-docker-01: Node Exporter and cAdvisor ─────────────────┤
dns-01: AdGuard Home -> Blackbox Exporter probes ─────────┤
jellyfin-01: Jellyfin -> Blackbox Exporter HTTP probe ────┤
cato: FastAPI, exporters, Alertmanager, self-scrape ─────┴──> Prometheus on cato
                                                                   ├──> Alerts to Alertmanager ──> SMTP provider
                                                                   └──> Grafana on cato ───> LAN client
```

Six monitoring services run in cato's Compose project. Prometheus has 12 configured scrape targets, including two probes for `dns-01` and one for `jellyfin-01`.

| Host         | Scrape job              | Endpoint              |
| ------------ | ----------------------- | --------------------- |
| cato         | `backend`               | `backend:8000`        |
| cato         | `prometheus`            | `prometheus:9090`     |
| cato         | `alertmanager`          | `alertmanager:9093`   |
| cato         | `node`                  | `node_exporter:9100`  |
| cato         | `cadvisor`              | `cadvisor:8080`       |
| vm-docker-01 | `vm-docker-01-node`     | `192.168.188.21:9100` |
| vm-docker-01 | `vm-docker-01-cadvisor` | `192.168.188.21:8081` |
| nas-01       | `nas-01-node`           | `192.168.188.11:9100` |
| pve-01       | `pve-01-node`           | `192.168.188.10:9100` |
| dns-01       | `adguard-dns`           | `blackbox_exporter:9115/probe` for `192.168.188.12:53` (two modules) |
| jellyfin-01  | `jellyfin-http`         | `blackbox_exporter:9115/probe` for `http://192.168.188.13:8096/health` |

Prometheus therefore monitors:

- FastAPI application behavior
- Raspberry Pi host resources
- Docker container resources, including the frontend container
- Prometheus and Alertmanager
- Docker VM host and container resources
- NAS availability, system resources, and backup telemetry
- Proxmox exporter availability, system resources, and backup telemetry
- AdGuard Home external and internal DNS resolution from cato
- Jellyfin HTTP health from cato and LXC 103 backup telemetry through the Proxmox scrape

#### FastAPI Metrics

FastAPI exposes Prometheus-compatible metrics through `/metrics`.

Application metrics include:

- HTTP request count
- Request rate
- HTTP status classes
- Request duration histograms
- Python process metrics

The existing `/health` endpoint remains responsible for simple liveness checking.

#### Host Metrics

The cato `node_exporter` container observes the Raspberry Pi host using read-only host filesystem mounts for `/proc`, `/sys`, and the root filesystem.

This provides host-level metrics including:

- CPU
- memory
- filesystem usage
- load
- uptime
- network activity

The cato exporter is reachable only through the internal Docker Compose network and does not publish a host port. The separately managed NAS exporter serves host metrics and reads the backup telemetry textfile.

#### Container Metrics

cAdvisor observes the Docker runtime and exposes per-container metrics including:

- CPU usage
- memory usage
- filesystem activity
- network traffic

The frontend container is automatically included in cAdvisor container metrics, so its CPU, memory, filesystem, and network activity are visible through the existing monitoring stack without requiring a separate frontend exporter.

Docker Compose service labels are retained in the metrics so Grafana can display readable service names such as `frontend`, `backend`, `postgres`, `prometheus`, and `grafana`.

cAdvisor does not publish port `8080` to the host.

#### Prometheus

Prometheus evaluates rules every 15 seconds. The default scrape interval is 15 seconds, and the `adguard-dns` and `jellyfin-http` jobs scrape every 60 seconds. Prometheus stores recent metrics in the persistent `prometheus_data` Docker volume.

The local TSDB is configured with both time and size retention.

```text
time: 7d
size: 1GB
```

The time and size settings govern block retention, whichever limit is reached first. Prometheus counts the write-ahead log and head chunks toward the size setting, but enforces retention by removing persistent blocks. Actual disk usage can therefore exceed the size setting. [Prometheus storage documentation](https://prometheus.io/docs/prometheus/3.13/storage/#operational-aspects)

Prometheus is bound only to:

```text
127.0.0.1:9090
```

and is therefore not directly exposed to LAN clients.

Prometheus configuration is stored in:

```text
monitoring/prometheus/prometheus.yml
```

The [Prometheus configuration](../monitoring/prometheus/prometheus.yml) registers the backup, operational, maintenance, and probe rules. Compose mounts `monitoring/prometheus/rules` read-only at `/etc/prometheus/rules`. With monitoring enabled, deployment recreates Blackbox Exporter and waits for its own HTTP listener before restarting Prometheus. This loads the current exporter configuration even when the bind-mounted file is the only change. Prometheus has its own readiness check. Inspect the targets and rule APIs to verify scrapes and rule evaluation.

#### Grafana

Grafana is the monitoring interface exposed to the trusted local network.

The Raspberry Pi deployment binds Grafana through the configured `GRAFANA_BIND_ADDRESS` on port `3000`.
Compose also maps `127.0.0.1:13000` to Grafana port `3000`. Remote access requires a separate Tailscale Serve HTTPS listener on TCP `8443` and a grant for approved devices. The frontend keeps HTTPS port `443`.

Grafana uses the persistent `grafana_data` Docker volume.

The Prometheus data source is provisioned from:

```text
monitoring/grafana/provisioning/datasources/prometheus.yml
```

Dashboard provisioning is configured through:

```text
monitoring/grafana/provisioning/dashboards/default.yml
```

Git stores the definitions for all six dashboards.

```text
monitoring/grafana/dashboards/rpi-01-overview.json
monitoring/grafana/dashboards/vm-docker-01-overview.json
monitoring/grafana/dashboards/nas-01-overview.json
monitoring/grafana/dashboards/pve-01-overview.json
monitoring/grafana/dashboards/dns-01-overview.json
monitoring/grafana/dashboards/jellyfin-01-overview.json
```

`cato Overview` uses the Grafana V2 resource schema. It shows Raspberry Pi availability and resources, container activity, and backup telemetry for four cato datasets. Prometheus continues to scrape FastAPI application metrics through the `backend` job.

`vm-docker-01 Overview` shows VM host and container metrics. `nas-01 Overview` uses 18 queries across 16 panels to show NAS availability, uptime, CPU, memory, filesystem capacity and utilization, disk and network throughput, and backup telemetry. The backup panels show the last successful backup and integrity check, their ages, the file age, and the collector status.

`pve-01 Overview` uses the existing `Homelab` provider and `prometheus` datasource. It shows host status and resource use alongside backup, validation, and latest-run values for VM 100, VM 101, and host configuration. Backup panels evaluate raw samples against the current successful scrape. **No data** identifies unavailable or untrusted values and **Never recorded** identifies a trusted zero historical success timestamp.

`dns-01 Overview` uses the same provider and datasource. Its eight panels show overall DNS availability, both probe results, durations from successful current scrapes, and recorded LXC 102 backup telemetry. Backup age is highlighted at seven days. The availability panel shows a confirmed failure even if the other probe is unavailable and requires both probes to pass before showing **Healthy**.

`jellyfin-01 Overview` shows the validated HTTP probe result and status code alongside four LXC 103 backup panels. Its backup panels use the same seven-day highlight, **No data**, and **Never recorded** mappings as the DNS dashboard.

The filesystem panels use the verified root mount (`/`, `/dev/mapper/pve-root`, `ext4`) and EFI system partition (`/boot/efi`, `/dev/nvme0n1p2`, `vfat`). They show the capacity and utilization of those mounted filesystems. Proxmox `local-lvm` thin-pool capacity, including VM storage capacity, requires separate telemetry. Disk throughput uses the physical `nvme0n1` device alone. Network throughput uses physical uplink `eno2`, a forwarding member of `vmbr0`. It covers traffic on that uplink, with internal guest traffic outside its measurement scope.

The dashboards are file-provisioned with UI updates disabled. NAS CPU, memory, and filesystem thresholds are visualization settings. The availability panel shows **Scrape failed** for a fresh `up = 0` and neutral **No data** for a missing or stale sample. Five NAS queries use `-1` as the Grafana presentation fallback for **No data**. The recording and alerting rules use the presence and validity of telemetry to determine state.

#### NAS Backup Telemetry

The NAS-side publisher writes Restic telemetry to `/var/lib/homelab-metrics/restic-nas-data.prom` for Node Exporter's textfile collector. Prometheus reads it through the `nas-01-node` scrape job.

| Metric                                                | Meaning                                                                     |
| ----------------------------------------------------- | --------------------------------------------------------------------------- |
| `homelab_backup_last_success_timestamp_seconds`       | Unix timestamp in seconds of the last successful backup.                    |
| `homelab_backup_last_check_success_timestamp_seconds` | Unix timestamp in seconds of the last successful integrity check.           |
| `node_textfile_mtime_seconds`                         | File modification time in Unix seconds, selected by the exact `file` label. |
| `node_textfile_scrape_error`                          | Collector-wide status. `0` is clean and `1` reports an error.               |

The two success values are event timestamps. The sample timestamp records when Prometheus collected the value. A recent scrape can carry an old success timestamp. File age measures publisher freshness, while success age measures protection freshness. The mtime was observed advancing in 60-second steps while both success timestamps stayed unchanged between successful Restic runs. Publishing throughout a complete Fedora offline period remains unverified.

An overdue backup means the last recorded success is at least 24 hours old, the recovery point objective (RPO). The timestamp contains no outcome for the latest attempt and provides no evidence of data loss. Temporary RPO violations are accepted when Fedora is unavailable. The integrity-check threshold is a rolling 604,800 seconds since the last success, with no schedule grace period.

The platform repository owns the scrape configuration, monitoring telemetry contract, dashboards, recording and alerting rules, validation, and operator procedures. NAS provisioning, network policy, storage inventory, backup design and scheduling, backup execution, and restore and disaster recovery are managed in [homelab-infrastructure](https://github.com/alessandro-arg/homelab-infrastructure).

#### Native Prometheus Alerting

Within the rule group, Prometheus evaluates five recordings before six native alerts. [`nas-backup` rule group](../monitoring/prometheus/rules/nas-backup.yml)

| Recording rule                            | Result                                                                          |
| ----------------------------------------- | ------------------------------------------------------------------------------- |
| `nas:successful_scrape_timestamp_seconds` | Sample timestamp of `up = 1` for `192.168.188.11:9100`, at most 60 seconds old. |
| `nas:textfile_collector_status`           | Current-scrape collector status when its value is `0` or `1`.                   |
| `nas:backup_metrics_file_age_seconds`     | Age of the valid current-scrape mtime for the exact backup metrics file.        |
| `nas:last_backup_age_seconds`             | Age of the valid last successful backup timestamp.                              |
| `nas:last_integrity_check_age_seconds`    | Age of the valid last successful integrity-check timestamp.                     |

The collector status, mtime, and success samples must belong to the same successful scrape. The event values must be finite Unix timestamps greater than zero and at or before evaluation time. Missing values and invalid timestamps leave the corresponding recordings absent. Each overdue alert also requires a clean collector and a valid file age below 180 seconds.

| Alert                       | Condition                                                                                                                                 | Hold | Severity   |
| --------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ---- | ---------- |
| `NASUnavailable`            | Failed or missing scrape, or no successful scrape sample at most 60 seconds old                                                           | `2m` | `critical` |
| `NASBackupOverdue`          | Trusted backup age ≥ 24 hours (86,400 seconds)                                                                                            | `5m` | `warning`  |
| `NASIntegrityCheckOverdue`  | Trusted integrity-check age ≥ 7 days (604,800 seconds)                                                                                    | `5m` | `warning`  |
| `NASBackupMetricsStale`     | Valid file age ≥ 180 seconds                                                                                                              | `1m` | `warning`  |
| `NASTextfileCollectorError` | Current collector status equals `1`                                                                                                       | `1m` | `warning`  |
| `NASBackupMetricsMissing`   | Collector status missing or invalid, or clean collector with missing or invalid mtime or a missing or invalid timestamp from a fresh file | `2m` | `warning`  |

An alert is **inactive** when the condition is absent, **pending** while the condition holds for less than its configured duration, and **firing** after the condition persists through that duration. Alerts retain `job` and `instance`, including when `up` disappears, and add `host=nas-01`, `service=nas-backup`, and the severity. The stale-file alert also carries the `file` label.

- If the NAS scrape is unavailable, the dependent alerts clear on evaluation. Only `NASUnavailable` is eligible, even during its hold.
- A known collector error suppresses the generic missing alert. With a clean collector, a stale file suppresses missing-timestamp diagnostics and both overdue alerts.
- An independently observed stale mtime can coexist with a collector error or invalid collector status. With a clean collector and fresh file, one invalid success timestamp can coexist with an overdue alert for the other operation. Both overdue alerts can fire together when both ages are valid.
- Recovery clears an alert on the next evaluation that no longer matches. A recurrence begins a new hold. A failed scrape becoming missing preserves the availability alert's timer. The missing-metrics alert also keeps its timer if the invalid field changes while the condition remains true.

Prometheus exposes alert state in its interface and API and sends firing and resolved alerts to Alertmanager. A complete cato outage prevents both evaluation and email delivery. See [Alertmanager Email](../README.md#alertmanager-email) for operator procedures and [Monitoring Troubleshooting](../README.md#monitoring-troubleshooting) for diagnostic queries.

#### Proxmox Backup Telemetry

The native Node Exporter on `pve-01` reads backup metrics from `/var/lib/homelab-metrics`, including `restic-proxmox-vm-100.prom`, `restic-proxmox-vm-101.prom`, and `restic-proxmox-host-config.prom`. LXC 102 and LXC 103 use the same textfile collector. The files are updated by backup events and can retain the same modification time between runs. Proxmox rules impose no file-age threshold.

The five datasets (`vm-100`, `vm-101`, `lxc-102` for `dns-01`, `lxc-103` for `jellyfin-01`, and `host-config`) each publish four gauges.

| Gauge | Meaning |
| --- | --- |
| `homelab_backup_last_success_timestamp_seconds` | Unix epoch seconds when the last successful, validated backup completed. |
| `homelab_backup_last_check_success_timestamp_seconds` | Unix epoch seconds of the last successful integrity check for the dataset. |
| `homelab_backup_last_run_success` | Latest run outcome, `1` for success or `0` for failure. |
| `homelab_backup_last_run_timestamp_seconds` | Unix epoch seconds when the latest run completed, regardless of outcome. |

The timestamp gauges describe event completion. A failed run preserves the previous successful backup and validation timestamps. A VM 100 failure before VM 101 starts leaves VM 101 telemetry unchanged. A zero historical success timestamp means no success has been recorded. VMA verification checks the VM archive, while the Restic integrity check covers the host configuration repository. A restore test is a separate operation.

VM backups are scheduled weekly on Sunday at 04:30 Europe/Berlin. The application-consistent LXC 103 backup starts Sundays at 05:00 Europe/Berlin and temporarily stops Jellyfin. Its recovery objectives are a seven-day RPO and a 48-hour RTO. The RP-02 alert threshold for the VMs and both LXCs is a rolling 604,800 seconds since successful validation completed. Daylight-saving changes, start delays, and differing run durations can push a regularly scheduled backup past the threshold. Only the five-minute alert hold applies. Host configuration backups are change-based and have no age threshold. Clock skew or an event published during a scrape can temporarily place a timestamp ahead of the scrape timestamp, which makes the value unusable until a scrape timestamp is at or after the event.

#### Proxmox Alert Evaluation

The [Proxmox rule group](../monitoring/prometheus/rules/proxmox-backup.yml) records the current successful scrape timestamp, the collector status, expected dataset markers, and the four validated gauges for each dataset. A scrape must have `up = 1` and be at most 60 seconds old. Collector and backup samples must share its sample timestamp. The dataset recordings require a clean collector, filter event timestamps to the interval from zero through the scrape timestamp, and require a positive last-run timestamp. Collector and run statuses must be `0` or `1`.

| Alert | Condition | Hold | Severity |
| --- | --- | --- | --- |
| `ProxmoxUnavailable` | Failed, missing, or expired successful scrape. | `2m` | critical |
| `ProxmoxVMBackupOverdue` | A VM or LXC backup is at least 604,800 seconds old or has a trusted zero backup success timestamp. | `5m` | warning |
| `ProxmoxBackupFailed` | Latest run status is failure and the last-run timestamp is valid. | `1m` | warning |
| `ProxmoxTextfileCollectorError` | The current successful scrape reports a collector error. | `1m` | warning |
| `ProxmoxBackupMetricsMissing` | Missing or invalid collector state at the target, or missing, invalid, or inconsistent required gauges for an expected dataset. | `2m` | warning |

The overdue rule retains the `ProxmoxVMBackupOverdue` name to preserve existing VM alert identities. The `dataset` label distinguishes `lxc-102` and `lxc-103` from the two VMs under the same Proxmox host and service labels.

A reported success requires a positive last-run timestamp and both positive historical success timestamps. A failure only requires a valid run status and run timestamp, so it can alert alongside an overdue backup or an unrelated missing field. Missing fields for the same dataset share one alert identity. An unavailable exporter suppresses all dependent alerts. A known collector error suppresses the dataset alerts and generic missing-metrics diagnostic. Scrape availability measures exporter reachability, and native Prometheus alerts require cato's Prometheus service to be running. [Troubleshooting queries](../README.md#monitoring-troubleshooting)

#### Cato Backup Telemetry

The cato Node Exporter reads four Restic textfiles through a read-only bind of `/var/lib/homelab-metrics`. Prometheus collects the gauges from `job="node", instance="node_exporter:9100"`. These gauges describe cato's primary copies on the NAS. Fedora copies have an independent workflow.

The publisher updates both historical success timestamps on success and preserves them on failure. The validation timestamp describes validation within the backup workflow. Every published outcome updates the last-run timestamp and status. A trusted zero historical timestamp means **Never recorded**. Files can keep their modification times between backup events.

The [cato rule group](../monitoring/prometheus/rules/cato-backup.yml) requires collector and dataset samples from the same successful scrape, at most 60 seconds old. An unavailable scrape or missing collector status triggers one target-level diagnostic. A collector error suppresses dataset alerts. PostgreSQL and Grafana are overdue after 24 hours and seven days, respectively, including when a valid zero indicates no recorded success. Application and host configuration backups run when needed and their ages are informational.

#### AdGuard Home DNS Monitoring

Prometheus scrapes `blackbox_exporter:9115/probe` on cato's Compose monitoring network with a 7-second timeout. The `adguard-dns` job passes `192.168.188.12:53` as the probe target, preserves it as `instance`, and uses `module` to distinguish the external and internal checks. Blackbox Exporter uses a 5-second timeout and has no published host port.

The [DNS rule group](../monitoring/prometheus/rules/adguard-dns.yml) records `probe_success` only when it is binary and shares a timestamp with the latest successful scrape, at most 120 seconds old. A valid failed result can trigger the probe's resolution alert. Missing, invalid, or stale data can trigger a single telemetry alert under `host=dns-01`, even when both targets disappear. The [synthetic tests](../monitoring/prometheus/tests/adguard-dns.test.yml) exercise failure and recovery without querying the resolver.

Both probes check A records over IPv4 UDP from cato. IPv6, TCP, other client paths, and other DNS records remain outside their coverage. The AdGuard Statistics Exporter is intentionally deferred because API authentication would travel over unencrypted HTTP and the extra exporter would add operational complexity for telemetry the homelab does not currently need.

#### Jellyfin HTTP Monitoring

The `jellyfin-http` job uses the shared Blackbox Exporter and its `jellyfin_health` module. The IPv4 GET probe requires HTTP 200 and a `Healthy` body, with redirects disabled. The module has a five-second timeout and Prometheus allows seven seconds for its scrape.

The [HTTP rules](../monitoring/prometheus/rules/jellyfin-http.yml) require the probe result and diagnostic status code to come from a successful scrape at most 120 seconds old. A validated failed probe can trigger `JellyfinUnavailable` after 15 minutes. A missing or invalid result can trigger `JellyfinHTTPMetricsMissing` after two minutes. Both use warning severity. The probe covers the path from cato to Jellyfin's health endpoint. [Production acceptance checks](../README.md#monitoring-troubleshooting)

#### Monitoring Network Exposure

The deployment intentionally exposes only the interfaces required by users:

```text
Trusted LAN on cato:
Frontend    192.168.188.170:8080
Grafana     192.168.188.170:3000

Loopback on cato:
FastAPI     127.0.0.1:8000
PostgreSQL  127.0.0.1:5432
Prometheus  127.0.0.1:9090
Grafana     127.0.0.1:13000

Internal cato Docker monitoring network:
node_exporter :9100
cAdvisor      :8080

Restricted external scrape path:
cato Prometheus -> nas-01 Node Exporter at 192.168.188.11:9100
cato Prometheus -> pve-01 Node Exporter at 192.168.188.10:9100
```

FastAPI defaults to a loopback host binding and the documented cato deployment uses that binding. Grafana is the trusted-LAN monitoring interface. Prometheus operator access uses cato loopback through an authorized SSH session.

#### Monitoring Persistence and Recovery

Prometheus and Grafana data are stored in persistent Docker volumes.

The cato monitoring services use Docker restart policies. The original cato stack was verified to recover automatically after a Raspberry Pi reboot.

After reboot:

- FastAPI returned healthy
- Prometheus became ready
- Grafana became available
- node_exporter and cAdvisor restarted
- the four original cato scrape targets returned `up = 1`
- the provisioned `Homelab Overview` dashboard became available without manual intervention

See the [NAS monitoring follow-up](roadmap.md#nas-monitoring-follow-up) for production acceptance of the NAS dashboard and live rule evaluation.

### PostgreSQL

PostgreSQL is the persistent data store.

In the containerized application stack, PostgreSQL runs as the `postgres` Docker Compose service.

The development database uses the `postgres_data` named volume:

```text
PostgreSQL container
        |
        v
postgres_data named volume
```

The container itself is disposable. Database files are stored in the named volume, allowing application data to remain available when the PostgreSQL container is restarted or recreated.

A separate `postgres_test` service is available for integration testing.

The test database does not use the development database's persistent volume and can be removed safely after integration tests.

### Alembic Migrations

Database schema changes are managed using Alembic.

Migration configuration is stored in:

```text
backend/alembic.ini
backend/migrations/
```

Alembic uses the application's `DATABASE_URL` and SQLAlchemy `Base.metadata`.

The current migration history contains the initial migration that creates the `applications` table with its required schema.

During normal container startup, the `migrate` Compose service executes:

```bash
alembic -c alembic.ini upgrade head
```

The migration service starts only after PostgreSQL becomes healthy.

The FastAPI backend starts only after the migration service exits successfully.

This ensures that the database schema is upgraded before the application begins serving requests.

## Request Flow

A normal application request follows this path:

```text
Client
   |
   | HTTP request
   v
FastAPI endpoint
   |
   | validated Pydantic model
   v
ApplicationRepository contract
   |
   v
SqlAlchemyApplicationRepository
   |
   v
SQLAlchemy Session
   |
   v
PostgreSQL
```

The result travels back through the same layers:

```text
PostgreSQL
   |
   v
SQLAlchemy record
   |
   v
Application model
   |
   v
FastAPI response
   |
   v
Client
```

Example creation flow:

```text
POST /applications
        |
        v
ApplicationCreate validation
        |
        v
SqlAlchemyApplicationRepository.create()
        |
        v
ApplicationRecord
        |
        v
SQLAlchemy commit
        |
        v
PostgreSQL
        |
        v
Application response
        |
        v
HTTP 201 Created
```

## Project Structure

```text
backend/
├── alembic.ini
├── migrations/
│   ├── env.py
│   └── versions/
├── pyproject.toml
├── src/
│   └── internship_tracker/
│       ├── __init__.py
│       ├── config.py
│       ├── database.py
│       ├── database_models.py
│       ├── dependencies.py
│       ├── main.py
│       ├── models.py
│       ├── repository.py
│       └── sqlalchemy_repository.py
└── tests/
    ├── integration/
    │   └── test_postgresql.py
    ├── test_applications.py
    ├── test_config.py
    ├── test_database.py
    ├── test_database_models.py
    ├── test_health.py
    ├── test_models.py
    └── test_sqlalchemy_repository.py
```

The monitoring integration lives under `monitoring/`.

```text
monitoring/
├── prometheus/
│   ├── prometheus.yml
│   ├── rules/cato-backup.yml
│   ├── rules/nas-backup.yml
│   ├── rules/proxmox-backup.yml
│   ├── tests/cato-backup.test.yml
│   ├── tests/nas-backup.test.yml
│   └── tests/proxmox-backup.test.yml
└── grafana/
    ├── dashboards/
    │   ├── rpi-01-overview.json
    │   ├── nas-01-overview.json
    │   ├── pve-01-overview.json
    │   └── vm-docker-01-overview.json
    └── provisioning/
```

The Prometheus config defines the scrape jobs and loads the rules. The rule file holds recording and alert expressions, the test file supplies synthetic samples and expected results, and the Grafana JSON defines the dashboard through the existing provisioning.

## Testing Strategy

The test suite uses several levels of testing.

### API Tests

FastAPI endpoint tests use `TestClient` together with a fresh `InMemoryApplicationRepository`.

These tests verify HTTP behavior without requiring a database.

They cover:

- Application creation
- Listing
- Retrieval
- Updating
- Deletion
- HTTP `404` behavior
- Request validation

### Repository Tests

`SqlAlchemyApplicationRepository` is tested using an in-memory SQLite database.

These tests verify the repository's CRUD behavior quickly without starting an external PostgreSQL service.

### PostgreSQL Integration Test

A separate integration test uses a real PostgreSQL test database.

It verifies the complete persistent path:

```text
FastAPI
|
v
SQLAlchemy repository
|
v
Psycopg
|
v
PostgreSQL
```

The integration test also applies the real Alembic migrations before exercising the database.

The test database is cleaned so that integration tests have isolated database state.

Integration tests are marked with:

```text
integration
```

This allows fast tests and database integration tests to be run separately.

### Monitoring Validation

The [permanent Prometheus suite](../monitoring/prometheus/tests/nas-backup.test.yml) covers all six alerts in 17 deterministic scenarios with 143 PromQL assertions and 14 alert-rule assertions. Independent local validation passed with the official Prometheus v3.13.1 image. The suite is part of the container-validation workflow.

Temporary dashboard checks verified 16 panels and 18 queries, including 379 PromQL evaluations across 42 scenarios. An isolated Grafana instance successfully provisioned the NAS dashboard, and a browser check verified neutral **No data** during simulated scrape failure. The temporary dashboard fixtures are outside the repository and CI suite.

The isolated Prometheus smoke test loaded and evaluated all 11 rules. All five recording metrics appeared during healthy synthetic telemetry and disappeared during simulated scrape failure. `NASUnavailable` progressed from inactive to pending to firing and returned to inactive after recovery. The other five alerts were inactive at every verified checkpoint. The disposable test containers were removed after validation.

The [permanent Proxmox suite](../monitoring/prometheus/tests/proxmox-backup.test.yml) exercises freshness boundaries, isolated dataset failures, successful-run consistency, alert suppression, and recovery. The container-validation workflow and the documented local procedure run the NAS, Proxmox, and cato suites using the pinned Prometheus image. The [Proxmox production acceptance checklist](roadmap.md#proxmox-monitoring-follow-up) tracks rollout and live read-only verification separately.

## Current Technical Decisions

### Repository Pattern

FastAPI endpoints depend on an application repository contract rather than SQLAlchemy directly.

This keeps HTTP logic independent from storage implementation details and makes isolated API testing straightforward.

### Separate API and Database Models

Pydantic models represent data entering and leaving the API.

SQLAlchemy models represent database tables.

Keeping these responsibilities separate avoids coupling the public API directly to the database schema.

### Environment-Based Configuration

Database connection information is supplied through environment variables.

Real database credentials are kept outside the Git repository.

### Alembic for Schema Management

Database tables are managed through migrations rather than being automatically created when the API starts.

This gives the database schema an explicit and version-controlled history.

### Full Replacement Updates

`PUT /applications/{application_id}` replaces all editable application fields.

Fields omitted from the request receive their model default values.

A future partial-update endpoint would use `PATCH`.

### Source Layout

The backend uses a `src` project layout to keep application code separate from configuration and tests.

### Layered Testing

The project intentionally uses different testing levels:

```text
many fast isolated tests
+
repository tests
+
a small number of real PostgreSQL integration tests
```

This provides useful confidence without making the whole test suite dependent on an external database.

## Future Architecture

Later phases may introduce:

- Authentication
- Kubernetes
- Centralized logging
- Distributed tracing
