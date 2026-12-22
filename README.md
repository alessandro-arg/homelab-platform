<p align="center">
  <img
    alt="Homelab Platform header"
    src="https://shieldcn.dev/header/surface.svg?title=Homelab+Platform&amp;subtitle=A+self-hosted+full-stack+platform+built+on+Raspberry+Pi+with+CI%2FCD%2C+monitoring+and+private+networking.&amp;logo=https%3A%2F%2Fcdn.simpleicons.org%2Fraspberrypi%2Fffffff&amp;mode=dark&amp;font=geist"
  />
</p>

<p align="center">
  <img alt="Self-Hosted" src="https://shieldcn.dev/badge/Self-Hosted.svg?variant=outline&amp;font=geist" />
  <img alt="FastAPI" src="https://shieldcn.dev/badge/FastAPI.svg?variant=outline&amp;font=geist&amp;logo=fastapi" />
  <img alt="Docker" src="https://shieldcn.dev/badge/Docker.svg?variant=outline&amp;font=geist&amp;logo=docker" />
  <img alt="Raspberry Pi" src="https://shieldcn.dev/badge/Raspberry_Pi.svg?variant=outline&amp;font=geist&amp;logo=raspberrypi" />
</p>

## Current Status

Phase 1: Backend Foundation - **Completed**

Phase 2: Persistent Storage - **Completed**

Phase 3: Containerization - **Completed**

Phase 4: Raspberry Pi Deployment - **Completed**

Phase 5: Automation and CI/CD - **Completed**

Phase 6: Monitoring and Homelab Dashboard - **Completed**

Phase 7: Frontend Application UI - **Completed**

Phase 8: Network Security and Private Remote Access - **Completed**

Phase 9A: Domain Improvements and Rejection Tracking - **Completed**

Phase 9B: Application Analytics API - **Completed**

Phase 9C: Analytics Dashboard - **Completed**

Phase 9D: German Frontend Localization - **Completed**

Phase 10: AI Job Description Analyzer - **Deferred / Optional**

Phase 11: Mobile-First Application Tracker UX - **Completed**

See the [Project Roadmap](docs/roadmap.md) for the completed Phase 11 scope and the Phase 10 deferral rationale.

The project currently provides:

- A FastAPI REST API
- An application domain model with Pydantic validation
- Complete CRUD operations for internship applications
- Optional structured rejection reasons with backend validation and PostgreSQL constraints
- An application analytics API summarizing currently stored applications
- PostgreSQL-backed persistent storage
- SQLAlchemy-based database access
- Alembic database migrations
- Repository-based separation between API and storage logic
- HTTP `404` handling for unknown applications
- Interactive OpenAPI documentation through Swagger UI
- A React and TypeScript frontend built with Vite
- Internship application overview, filtering, and CRUD workflows
- An analytics dashboard with CSS-only visualizations, refreshed after successful create, update, and delete operations
- German-only frontend presentation with German date and month formatting
- A production multi-stage frontend Docker image
- Unprivileged Nginx serving the production frontend
- Nginx reverse proxying `/api/*` requests to FastAPI
- Docker-internal frontend-to-backend communication
- Trusted-LAN frontend access plus private Tailscale HTTPS access
- Frontend health checks and automated deployment validation
- Automated testing with pytest
- Isolated PostgreSQL integration testing
- Containerized React frontend and FastAPI backend
- Docker Compose orchestration for the frontend, FastAPI, and PostgreSQL
- Automatic Alembic migrations during container startup
- Docker health checks for PostgreSQL, FastAPI, and the frontend
- Automated container smoke validation
- ARM64 Raspberry Pi deployment
- Local-network access to the deployed frontend
- FastAPI restricted to the Raspberry Pi loopback interface
- Automatic frontend, backend, PostgreSQL, and monitoring recovery after Raspberry Pi reboot
- GitHub Actions continuous integration
- Automatic fast and PostgreSQL integration testing
- Automatic Docker Compose and container smoke validation
- Secure GitHub Actions deployment through Tailscale
- Automatic deployment of validated `main` changes to the Raspberry Pi
- Exact-commit deployment verification
- Post-deployment migration and health validation
- Prometheus metrics collection and bounded time-series retention
- FastAPI application metrics through `/metrics`
- Raspberry Pi host monitoring with node_exporter
- Docker container monitoring with cAdvisor
- Grafana dashboards on the trusted local network
- Persistent Prometheus and Grafana storage
- Provisioned Prometheus Grafana data source
- Version-controlled `Homelab Overview` Grafana dashboard
- Dedicated `nas-01 Overview` dashboard for NAS system, storage, network, and backup telemetry
- Native Prometheus recording and alerting rules for NAS availability and backup telemetry
- Dedicated `pve-01 Overview` dashboard and native Prometheus alerts for Proxmox and its backups
- Automatic monitoring-stack deployment through the existing CI/CD workflow
- Explicit Docker Compose network segmentation for application, data, monitoring, and test traffic
- Reduced unnecessary container-to-container reachability
- Raspberry Pi host firewall with deny-by-default incoming policy
- SSH public-key authentication for manual administration
- SSH password authentication and root SSH login disabled
- Private Tailscale HTTPS access to the frontend
- Tailscale Serve proxying through a loopback-only frontend entry point
- Least-privilege Tailscale grants for personal frontend access, Fedora administration, and GitHub Actions deployment
- No application router port forwarding or public Internet ingress

Application data is stored persistently in PostgreSQL and remains available when the FastAPI backend restarts.

Application analytics summarize the current stored dataset. They do not represent historical status transitions or a conversion funnel.

The NAS integration has passed independent local validation. See the [Phase 6 NAS monitoring follow-up](docs/roadmap.md#nas-monitoring-follow-up) for rollout and production acceptance.

## Available API Endpoints

| Method   | Endpoint                         | Description                               |
| -------- | -------------------------------- | ----------------------------------------- |
| `GET`    | `/health`                        | Check whether the backend is healthy      |
| `POST`   | `/applications`                  | Create an internship application          |
| `GET`    | `/applications`                  | List all internship applications          |
| `GET`    | `/applications/{application_id}` | Retrieve one application                  |
| `PUT`    | `/applications/{application_id}` | Replace an existing application           |
| `DELETE` | `/applications/{application_id}` | Delete an application                     |
| `GET`    | `/analytics/applications`        | Summarize currently stored applications   |
| `GET`    | `/metrics`                       | Prometheus-compatible application metrics |

The browser requests `/api/analytics/applications` through the existing Nginx proxy, which forwards it to the backend `/analytics/applications` route.

## Project Goals

- Build a complete internship application tracker
- Learn backend development with Python and FastAPI
- Build persistent application storage with PostgreSQL
- Build a React and TypeScript frontend
- Containerize the application with Docker
- Deploy and operate it on a Raspberry Pi
- Learn CI/CD, monitoring, networking, and self-hosting practices
- Continue improving Docker and container operations before introducing Kubernetes
- Evaluate Kubernetes later when it provides meaningful learning value

## Repository Structure

```text
homelab-platform/
├── .github/
│   └── workflows/
│       └── ci.yml
├── backend/
│   ├── alembic.ini
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── migrations/
│   │   ├── env.py
│   │   └── versions/
│   ├── pyproject.toml
│   ├── src/
│   │   └── internship_tracker/
│   │       ├── __init__.py
│   │       ├── analytics.py
│   │       ├── config.py
│   │       ├── database.py
│   │       ├── database_models.py
│   │       ├── dependencies.py
│   │       ├── main.py
│   │       ├── models.py
│   │       ├── repository.py
│   │       └── sqlalchemy_repository.py
│   └── tests/
│       ├── integration/
│       │   └── test_postgresql.py
│       ├── test_analytics.py
│       ├── test_analytics_api.py
│       ├── test_applications.py
│       ├── test_config.py
│       ├── test_database.py
│       ├── test_database_models.py
│       ├── test_health.py
│       ├── test_models.py
│       └── test_sqlalchemy_repository.py
├── frontend/
│   ├── src/
│   ├── .dockerignore
│   ├── Dockerfile
│   ├── nginx.conf
│   ├── package.json
│   ├── package-lock.json
│   └── vite.config.ts
├── docs/
│   ├── architecture.md
│   ├── domain-model.md
│   ├── project.md
│   └── roadmap.md
├── monitoring/
│   ├── prometheus/
│   │   ├── prometheus.yml
│   │   ├── rules/
│   │   │   ├── jellyfin-http.yml
│   │   │   ├── nas-backup.yml
│   │   │   └── proxmox-backup.yml
│   │   └── tests/
│   │       ├── jellyfin-http.test.yml
│   │       ├── nas-backup.test.yml
│   │       └── proxmox-backup.test.yml
│   └── grafana/
│       ├── dashboards/
│       │   ├── jellyfin-01-overview.json
│       │   ├── rpi-01-overview.json
│       │   ├── nas-01-overview.json
│       │   ├── pve-01-overview.json
│       │   └── vm-docker-01-overview.json
│       └── provisioning/
│           ├── dashboards/
│           │   └── default.yml
│           └── datasources/
│               └── prometheus.yml
├── scripts/
│   ├── deploy.sh
│   └── validate-containers.sh
├── .env.example
├── compose.yaml
└── README.md
```

## Containerized Application

The complete application stack can run with Docker Compose.

The normal application stack contains:

- `postgres` - persistent PostgreSQL database
- `migrate` - one-shot Alembic migration service
- `backend` - FastAPI application
- `frontend` - React application served by unprivileged Nginx
- `postgres_test` - optional isolated PostgreSQL service for integration tests

Start the application stack from the repository root:

```bash
docker compose up --build -d
```

Docker Compose starts the services in the following order:

```text
PostgreSQL
    |
    | health check passes
    v
Alembic migrations
    |
    | exit successfully
    v
FastAPI backend
    |
    | health check passes
    v
Frontend / Nginx
    |
    | frontend health check passes
    v
Application ready
```

Check the current state:

```bash
docker compose ps -a
```

When the Docker Compose stack is running locally, the frontend is available at:

- Application UI: `http://127.0.0.1:8080`

The backend remains available locally at:

- Health check: `http://127.0.0.1:8000/health`
- Interactive API documentation: `http://127.0.0.1:8000/docs`
- OpenAPI schema: `http://127.0.0.1:8000/openapi.json`

Normal browser use goes through the frontend. Requests under `/api/*` are proxied by Nginx to the FastAPI backend through the Docker Compose network.

Inspect service logs:

```bash
docker compose logs frontend
docker compose logs backend
docker compose logs migrate
docker compose logs postgres
```

Stop and remove the application containers and Compose network:

```bash
docker compose down
```

The PostgreSQL named volume is preserved by this command, so application data remains available on the next startup.

Do not use `docker compose down -v` unless the PostgreSQL data should intentionally be deleted.

### Container Database Configuration

Host-side development connects to PostgreSQL through the published host port:

```text
localhost:5432
```

Containers communicate through the internal Docker Compose network instead.

The FastAPI and migration containers connect to PostgreSQL using the Compose service name:

```text
postgres:5432
```

Inside a container, `localhost` refers to that same container and cannot be used to reach the PostgreSQL container.

### Database Migrations

Migrations run automatically when the normal Compose stack starts.

They can also be executed manually with:

```bash
docker compose run --rm migrate
```

Check the current Alembic revision from the backend container:

```bash
docker compose exec backend alembic -c alembic.ini current
```

### Container Validation

Run the automated container smoke validation from the repository root:

```bash
./scripts/validate-containers.sh
```

The validation:

1. Builds the backend and frontend images.
2. Recreates the application containers.
3. Verifies that Alembic migrations completed successfully.
4. Waits for the FastAPI backend to become healthy.
5. Waits for the frontend container to become healthy.
6. Checks the backend health and applications endpoints.
7. Checks the frontend application entry point.
8. Checks `/api/health` and `/api/applications` through the Nginx reverse proxy.

The PostgreSQL named volume is preserved during validation.

The container-validation job also checks both Compose configurations, validates Blackbox Exporter configuration, and runs the Prometheus config, rule, and unit-test checks. See [Monitoring Validation](#monitoring-validation) for the local commands.

### Container Troubleshooting

Check the state of all application services:

```bash
docker compose ps -a
```

Inspect service logs:

```bash
docker compose logs backend
docker compose logs migrate
docker compose logs postgres
```

Follow backend logs while the application is running:

```bash
docker compose logs -f backend
```

Rebuild and recreate the application containers:

```bash
docker compose up --build --force-recreate -d
```

If the backend does not start, check whether the migration service completed successfully:

```bash
docker compose ps -a migrate
docker compose logs migrate
```

Check the database migration revision from the running backend container:

```bash
docker compose exec backend alembic -c alembic.ini current
```

If PostgreSQL is unavailable, verify that it is healthy:

```bash
docker compose ps postgres
docker compose logs postgres
```

The application containers and Compose network can be recreated without deleting persistent PostgreSQL data:

```bash
docker compose down
docker compose up --build -d
```

The `postgres_data` named volume is preserved by `docker compose down`.

Using `docker compose down -v` also removes the persistent database volume and should only be used when the development database is intentionally being reset.

## Raspberry Pi Deployment

The containerized application can be deployed to an ARM64 Raspberry Pi running Ubuntu Server.

The current homelab deployment uses:

- Raspberry Pi with Ubuntu Server 24.04 LTS
- ARM64 (`aarch64`)
- Docker Engine and Docker Compose
- A Git checkout at `/opt/homelab-platform`
- A persistent PostgreSQL Docker volume
- Frontend exposed only on the trusted local network
- FastAPI exposed only on the Raspberry Pi loopback interface
- PostgreSQL exposed only on the Raspberry Pi loopback interface
- Nginx proxying frontend `/api/*` requests to FastAPI through Docker networking

### Deployment Configuration

Create a deployment-specific `.env` file on the Raspberry Pi.

The `.env` file is ignored by Git and must contain the real deployment credentials:

```text
BACKEND_BIND_ADDRESS=127.0.0.1
FRONTEND_BIND_ADDRESS=<raspberry-pi-lan-ip>

POSTGRES_USER=tracker
POSTGRES_PASSWORD=<strong-password>
POSTGRES_DB=internship_tracker
```

Protect the file:

```bash
chmod 600 .env
```

Do not commit deployment credentials to Git.

### Initial Deployment

Clone the repository to the Raspberry Pi:

```bash
sudo mkdir -p /opt/homelab-platform
sudo chown "$USER:$USER" /opt/homelab-platform

git clone https://github.com/alessandro-arg/homelab-platform.git /opt/homelab-platform
cd /opt/homelab-platform
```

Start the application:

```bash
docker compose up --build -d
```

Verify the deployment:

```bash
docker compose ps -a
docker compose logs migrate
```

The expected runtime state is:

```text
postgres   running and healthy
migrate    exited successfully
backend    running and healthy
frontend   running and healthy
```

### Local Network Access

The frontend is the single application entry point for trusted devices on the local network.

It is bound to the Raspberry Pi LAN address through `FRONTEND_BIND_ADDRESS`:

```text
http://<raspberry-pi-lan-ip>:8080
```

Browser API requests use `/api/*`. Nginx forwards those requests to the FastAPI `backend` service through the internal Docker Compose network.

The backend remains bound to:

```text
127.0.0.1:8000
```

PostgreSQL remains bound to:

```text
127.0.0.1:5432
```

Neither FastAPI nor PostgreSQL is directly exposed to other LAN devices.

### Automatic Deployment

Changes merged into `main` are deployed automatically through GitHub Actions after validation succeeds.

The deployment pipeline performs:

```text
Push to main
    |
    v
Fast tests
PostgreSQL integration test
Frontend validation
Container validation (Compose, Blackbox Exporter, Prometheus, Alertmanager, application smoke test)
    |
    | all validation succeeds
    v
Temporary Tailscale connection
    |
    v
SSH to Raspberry Pi
    |
    v
Verify clean deployment checkout
    |
    v
Verify origin/main matches the validated GitHub commit
    |
    v
Fast-forward deployment checkout
    |
    v
Validate Alertmanager config and password file if monitoring is enabled
    |
    v
docker compose up --build -d
    |
    v
Recreate Blackbox Exporter and check exporter and Alertmanager readiness if monitoring is enabled
    |
    v
Restart Prometheus and check readiness if it is running
    |
    v
Verify Alembic migration
    |
    v
Verify backend health
    |
    v
Verify frontend health
    |
    v
Verify backend API endpoints
    |
    v
Verify frontend and proxied API endpoints
```

The Raspberry Pi deployment keeps its existing untracked `.env` file and persistent PostgreSQL named volume.

A failed CI validation prevents the deployment job from running.

### Manual Deployment Fallback

If automated deployment is unavailable, use Bash to update the Raspberry Pi manually.

```bash
(
  set -euo pipefail
  cd /opt/homelab-platform

  git status
  git fetch origin main
  git merge --ff-only origin/main

  docker compose up --build -d

  compose_services="$(docker compose config --services)"
  if grep -qx blackbox_exporter <<< "$compose_services"; then
    docker compose up -d --no-deps --force-recreate blackbox_exporter
    blackbox_ready=false
    for _ in {1..30}; do
      if docker compose exec -T blackbox_exporter wget -q -T 2 -O /dev/null http://127.0.0.1:9115/-/healthy </dev/null; then
        blackbox_ready=true
        break
      fi
      sleep 1
    done
    if [[ "$blackbox_ready" != true ]]; then
      echo "Blackbox Exporter did not become ready." >&2
      docker compose logs blackbox_exporter
      exit 1
    fi
  fi

  if docker compose ps --services --status running | grep -qx prometheus; then
    docker compose restart prometheus
    prometheus_ready=false
    for _ in {1..30}; do
      if curl -fsS http://127.0.0.1:9090/-/ready >/dev/null; then
        prometheus_ready=true
        break
      fi
      sleep 1
    done

    if [[ "$prometheus_ready" != true ]]; then
      echo "Prometheus did not become ready." >&2
      docker compose logs prometheus
      exit 1
    fi
  fi

  docker compose ps -a
)
```

With monitoring enabled, recreating only Blackbox Exporter loads its current bind-mounted configuration before the Prometheus restart. The readiness check queries the exporter's own `/-/healthy` endpoint. Jellyfin availability is evaluated separately by Prometheus. Restarting Prometheus loads its current scrape configuration and rules, and its readiness check confirms it can serve requests.

For a manual rollout with monitoring enabled, follow [Alertmanager provisioning](#alertmanager-email) before starting Compose and verify `curl -fsS http://127.0.0.1:9093/-/ready` afterward.

Do not use:

```bash
docker compose down -v
```

unless persistent PostgreSQL data should intentionally be destroyed.

### CI/CD Troubleshooting

If a deployment does not complete, first inspect the failed GitHub Actions job.

A failed validation job prevents the deployment job from running.

For deployment failures, check:

- Whether the Tailscale connection succeeded
- Whether SSH authentication succeeded
- Whether the Raspberry Pi deployment checkout is clean and on `main`
- Whether the deployed commit matches `origin/main`
- Whether the migration service exited successfully
- Whether PostgreSQL, the backend, and the frontend are healthy

On the Raspberry Pi, inspect the deployment with:

```bash
cd /opt/homelab-platform

git status
git log -1 --oneline

docker compose ps -a
docker compose logs migrate
docker compose logs frontend
docker compose logs backend
docker compose logs postgres
```

Verify the API manually with:

```bash
curl --fail "http://<raspberry-pi-lan-ip>:8080/api/health"
```

Do not use `docker compose down -v` while troubleshooting unless deleting the PostgreSQL data is intentional.

### Reboot Recovery

The long-running `frontend`, `backend`, `postgres`, and monitoring services use Docker restart policies.

Docker starts automatically with Ubuntu, allowing the application stack to recover after a normal Raspberry Pi reboot.

The PostgreSQL named volume preserves application data across container and host restarts. Frontend, backend, PostgreSQL, and monitoring recovery after a Raspberry Pi reboot has been verified.

## Monitoring

The optional monitoring stack runs through the Docker Compose `monitoring` profile.

It contains:

- `prometheus` - metrics collection, time-series storage, and rule evaluation
- `alertmanager` - grouped email notifications for Prometheus alerts
- `blackbox_exporter` - AdGuard Home DNS probes and the Jellyfin HTTP health probe
- `node_exporter` - Raspberry Pi host metrics
- `cadvisor` - Docker container metrics
- `grafana` - dashboards and visualization

FastAPI exposes Prometheus-compatible application metrics through:

```text
/metrics
```

The `/health` and `/metrics` endpoints are excluded from HTTP request statistics so health checks and Prometheus scraping do not appear as application traffic.

### Monitoring Architecture

```text
cato local targets ────────┐
vm-docker-01 exporters ────┤
nas-01 Node Exporter ──────┼──> Prometheus on cato ───> Grafana on cato
pve-01 Node Exporter ──────┘
```

The six cato monitoring containers run on the Compose monitoring network. Prometheus evaluates rules every 15 seconds and scrapes 12 targets, including two AdGuard DNS probes and one Jellyfin HTTP probe every 60 seconds.

Prometheus, Alertmanager, and Grafana use persistent Docker volumes. Prometheus has `7d` time retention and a `1GB` size retention setting. See [Monitoring Architecture](docs/architecture.md#monitoring-architecture) for the scrape topology, storage behavior, and alert rules.

### Start Monitoring

Provision the [Alertmanager host files](#alertmanager-email), then enable monitoring with:

```bash
docker compose --profile monitoring up --build -d
```

On the Raspberry Pi, the deployment-specific `.env` contains:

```text
COMPOSE_PROFILES=monitoring
```

so the existing deployment workflow automatically includes the monitoring services.

### Network Exposure

The Raspberry Pi deployment exposes:

```text
Frontend   <raspberry-pi-lan-ip>:8080
Grafana    <raspberry-pi-lan-ip>:3000
```

The following interfaces are not exposed directly to the LAN:

```text
FastAPI      127.0.0.1:8000
PostgreSQL   127.0.0.1:5432
Prometheus   127.0.0.1:9090
Grafana      127.0.0.1:13000 (Tailscale Serve target)
Alertmanager 127.0.0.1:9093
Blackbox Exporter cato Docker monitoring network only
node_exporter cato Docker monitoring network only
cAdvisor      cato Docker monitoring network only
```

The NAS and Proxmox exporters provide restricted scrape endpoints for cato. Use Grafana on the trusted LAN or Prometheus through authorized access to cato when investigating their metrics.

### Alertmanager Email

Before merging a rollout to `main`, provision `/etc/homelab-platform/alertmanager/` on cato. Use the [example config](monitoring/alertmanager/alertmanager.example.yml) to create `alertmanager.yml` with the provider's SMTP host, approved sender, username, and recipient. Put the SMTP credential in a separate `smtp_password` file in the same directory. The example uses implicit TLS on port 465. For STARTTLS on port 587, set `smtp_force_implicit_tls: false` and keep `smtp_require_tls: true`. Keep certificate verification enabled.

Use restrictive host permissions, such as `0750` for the directory and `0640` for the files, with ownership or group access that lets the image's `nobody` user read both files. Compose mounts the directory read-only and requires it to exist. Maintain the live configuration separately from the Git checkout and include it and the password file in protected configuration backups. CI checks the example, and the deployment script checks the live YAML and password-file access before starting services.

For a config update, stage `alertmanager.next.yml` in the same directory with the live file's ownership and permissions. Apply the route, receiver, and inhibition changes to a copy of the live configuration, using the existing SMTP settings and operator address. Keep a protected rollback copy. Stage and verify the maintenance route before deploying its Prometheus rule so the reminder goes directly to its dedicated receiver.

```bash
docker compose exec -T alertmanager /bin/amtool check-config /etc/alertmanager/alertmanager.next.yml
docker compose exec -T alertmanager /bin/amtool config routes test \
  --config.file=/etc/alertmanager/alertmanager.next.yml --verify.receivers=maintenance-email \
  alertname=MonthlyMaintenanceReminder maintenance=monthly severity=info
docker compose exec -T alertmanager /bin/amtool config routes test \
  --config.file=/etc/alertmanager/alertmanager.next.yml --verify.receivers=email \
  alertname=NASUnavailable host=nas-01 severity=critical
# After both routing checks pass, atomically rename alertmanager.next.yml over alertmanager.yml on the host.
curl -fsS -X POST http://127.0.0.1:9093/-/reload
curl -fsS http://127.0.0.1:9093/-/ready
```

Check `docker compose logs --since 5m alertmanager` for the reload result. If the reload fails, atomically restore the protected copy and repeat the reload and readiness checks. For a full rollback after deployment, remove the reminder rule and let any active reminder expire before removing its route.

After rollout, verify that Prometheus lists `alertmanager:9093` in `/api/v1/alertmanagers`. On a healthy stack, expect 12/12 scrape targets up, both DNS probe results and the Jellyfin probe result equal to 1, eight filesystem utilization series, and 26 healthy alert rules (25 incidents and one reminder). To test incident email, submit one self-expiring alert from an SSH session on cato.

```bash
test_host="smtp-test-$(date -u +%s)"
expires_at="$(date -u -d '+5 minutes' +%FT%TZ)"
curl -fsS -H 'Content-Type: application/json' --data-binary @- \
  http://127.0.0.1:9093/api/v2/alerts <<EOF
[{"labels":{"alertname":"SMTPDeliveryTest","host":"$test_host","severity":"warning"},
  "annotations":{"summary":"Controlled Alertmanager email test"},"endsAt":"$expires_at"}]
EOF
```

Expect one firing email after about a minute and one resolved email on the next 15-minute group interval. For a maintenance test, use a distinct name such as `MonthlyMaintenanceReminderTest` with `maintenance="monthly"` and `severity="info"`. Expect one firing email and no resolved email. A complete cato outage stops alert evaluation and email delivery because Prometheus and Alertmanager both run there.

### Operational Alerts

Incident email groups by host and severity with a one-minute initial wait, 15-minute group interval, 24-hour repeat interval, and resolved notifications. `DockerVMUnavailable` and `BackendUnavailable` fire after two minutes without a fresh, successful scrape (latest `up` is zero, missing, or older than 60 seconds). The Docker VM rule checks Node Exporter. The backend rule checks `/metrics`, so database-backed requests or the frontend can fail even while the scrape succeeds.

`FilesystemSpaceLow` fires above 85% for 15 minutes. `FilesystemSpaceCritical` fires above 95% for five minutes and suppresses warning notifications for the same `host`, `instance`, and `mountpoint` while critical is firing. An earlier warning may already have reached the operator. Query `homelab:filesystem_used_percent` to inspect the allowlist. It uses `100 * (1 - available / size)` and requires valid gauges from the same recent, successful scrape. An absent series means capacity is unknown.

| Host           | Scrape job          | Instance              | Mountpoint                                                   | Type   |
| -------------- | ------------------- | --------------------- | ------------------------------------------------------------ | ------ |
| `cato`         | `node`              | `node_exporter:9100`  | `/`                                                          | `ext4` |
| `cato`         | `node`              | `node_exporter:9100`  | `/boot/firmware`                                             | `vfat` |
| `nas-01`       | `nas-01-node`       | `192.168.188.11:9100` | `/`                                                          | `ext4` |
| `nas-01`       | `nas-01-node`       | `192.168.188.11:9100` | `/boot/efi`                                                  | `vfat` |
| `nas-01`       | `nas-01-node`       | `192.168.188.11:9100` | `/srv/dev-disk-by-uuid-e26c44c4-02cf-452b-b463-1768317ed748` | `ext4` |
| `pve-01`       | `pve-01-node`       | `192.168.188.10:9100` | `/`                                                          | `ext4` |
| `pve-01`       | `pve-01-node`       | `192.168.188.10:9100` | `/boot/efi`                                                  | `vfat` |
| `vm-docker-01` | `vm-docker-01-node` | `192.168.188.21:9100` | `/`                                                          | `ext4` |

### AdGuard DNS Alerts

Blackbox Exporter probes `dns-01` at `192.168.188.12:53` over IPv4 UDP every minute. `dns_external` checks for an A record for `github.com` and rejects `0.0.0.0`. `dns_internal` expects `nas-01.home.arpa` to resolve to `192.168.188.11`.

`AdGuardExternalDNSResolutionFailed` and `AdGuardInternalDNSResolutionFailed` warn after three minutes of valid failed probes. `AdGuardDNSMetricsMissing` warns when monitoring has lacked a valid result for one or both probes for two minutes. In Prometheus, compare `up{job="adguard-dns"}`, `probe_success{job="adguard-dns"}`, and `adguard:dns_probe_result` by `module`. `up=1` confirms that the exporter returned metrics. A recorded result of `1` confirms the DNS check passed, `0` confirms it failed, and an absent result means the state is unknown.

The two A record checks cover the path from cato over IPv4 UDP. IPv6, DNS over TCP, and other client paths are outside that coverage. AdGuard statistics collection is deferred while API authentication would travel over unencrypted HTTP. The probes cover the current monitoring need without a separate exporter to operate.

### Secondary DNS (dns-02)

A secondary AdGuard Home instance runs on cato as an independent Docker Compose project, providing a separate DNS failure domain from dns-01 on Proxmox.

- Compose configuration: `deploy/dns-02/compose.yaml`
- DNSv4 endpoint: `192.168.188.170:53` (TCP and UDP)
- DNSv6 endpoint: `[fd6f:8bc5:5ec:0:dea6:32ff:fe6a:c5dd]:53` (TCP and UDP)
- Management endpoint: `127.0.0.1:3001`
- Persistent data: `/opt/dns-02/conf` and `/opt/dns-02/work`

The deployment uses a pinned AdGuard Home image and independent Quad9 container DNS resolvers. DHCP remains managed by the FRITZ!Box.

#### Deployment

The existing CI/CD workflow validates the Compose configuration and runs an isolated dual-stack container smoke test before deploying to cato. Secondary DNS is deployed in a separate workflow step after the application and monitoring deployment succeeds. Both steps verify the expected commit, and production deployments are serialized. A DNS verification failure fails the workflow without changing the successful application step result.

The secondary DNS deployment script prepares persistent directories, starts the service and verifies web readiness. After initial configuration, it verifies DNS resolution over TCP and UDP using both IPv4 and IPv6.

The dedicated Docker bridge network supports both address families. Existing IPv4-only AdGuard networks are automatically recreated during deployment without removing persistent configuration or working data.

The host directory `/opt/dns-02` must be provisioned with deployment-user ownership before the initial deployment.

#### Management access

Access the management interface through an authorized SSH tunnel:

```bash
ssh -N -L 3001:127.0.0.1:3001 user@192.168.188.170
```

Open `http://127.0.0.1:3001` locally.

During initial setup, configure the internal web interface on port 3000 and DNS on port 53. Disable DHCP and configure upstream DNS independently of dns-01.

#### Operational boundaries

Persistent configuration, credentials and runtime data must not be committed to Git. Include the persistent directories in the protected cato backup and recovery procedure, and validate restoration before relying on DNS redundancy in production.

Changes to household DNS distribution must be validated
for both IPv4 and IPv6. Running two DNS servers alone
does not guarantee failover.

#### Failover validation

On 2026-12-20, a controlled dns-01 service outage was
simulated with an automatic recovery timer.

- Direct DNS requests to dns-01 failed as expected.
- The initial DNS request through the FRITZ!Box timed out.
- A subsequent request after a 15-second wait succeeded.
- The dns-02 query log confirmed DNS traffic from the
  FRITZ!Box over IPv6.
- After restoring dns-01, direct and FRITZ!Box DNS
  resolution were verified successfully.

Failover was successful under the tested conditions,
but it was not instantaneous. The exact failover
delay was not measured.

### Jellyfin HTTP and Backup Monitoring

The `jellyfin-http` job uses Blackbox Exporter to check `http://192.168.188.13:8096/health` each minute. A healthy response is HTTP 200 with a `Healthy` body. `JellyfinUnavailable` warns after 15 minutes of validated failed probes. `JellyfinHTTPMetricsMissing` warns after two minutes without a valid result from a recent successful scrape. The HTTP status code is diagnostic.

The application-consistent LXC 103 backup starts Sundays at 05:00 Europe/Berlin and temporarily stops Jellyfin. Short interruptions are visible in Grafana. A continuous outage that reaches the hold alerts during a backup as well. The backup uses the existing seven-day Proxmox deadline.

### Monthly Maintenance Reminder

`MonthlyMaintenanceReminder` becomes active from 08:00 through 08:09:59 UTC on the first day of each month. The dedicated email receiver matches `maintenance="monthly"` and `severity="info"`. It sends one email on the first evaluation and delivery cycle under normal operation. It groups by alert name, has no initial wait, checks updates every five minutes, and allows repeats only after 24 hours. The receiver suppresses resolved mail. The email checklist is for the operator to carry out manually.

A short interruption can delay delivery if the stack recovers within the window. An outage spanning the window can skip that month, with no automatic catch-up. Lost Alertmanager notification state or ambiguous SMTP delivery can produce a duplicate.

### Grafana Dashboards

Grafana uses a provisioned Prometheus data source.

`cato Overview` shows cato host, container, and backup metrics. [Dashboard definition](monitoring/grafana/dashboards/rpi-01-overview.json)

- Raspberry Pi scrape availability, CPU, memory, load, root filesystem usage, and uptime
- Container CPU, memory, and network activity
- Backup and validation history, latest run outcome, and textfile collector status for cato's primary NAS backups

[vm-docker-01 Overview](monitoring/grafana/dashboards/vm-docker-01-overview.json) shows host and container metrics for the Docker VM.

[nas-01 Overview](monitoring/grafana/dashboards/nas-01-overview.json) contains 16 panels with 18 queries. It shows availability, uptime, CPU, memory, filesystem capacity and utilization, disk and network throughput, and backup and integrity-check freshness. It also shows the backup metrics file age and textfile collector status. Unavailable telemetry is shown as neutral **No data**.

[pve-01 Overview](monitoring/grafana/dashboards/pve-01-overview.json) shows Proxmox host resources and backup telemetry for **VM 100**, **VM 101**, and **Host configuration**. The filesystem panels cover the root and EFI mounts. Disk throughput covers the physical `nvme0n1` device and network throughput covers the physical `eno2` uplink. VM thin-pool capacity is outside the dashboard’s scope.

[dns-01 Overview](monitoring/grafana/dashboards/dns-01-overview.json) shows external and local DNS results, duration for successful probes, and backup telemetry for **LXC 102**. Overall DNS availability is healthy when both probes pass, failed when either probe confirms failure, and **No data** when the result is otherwise unknown.

[`jellyfin-01 Overview`](monitoring/grafana/dashboards/jellyfin-01-overview.json) shows service availability, HTTP status, and backup telemetry for **LXC 103**.

The six dashboards are file-provisioned with UI updates disabled. After deployment, open `http://<raspberry-pi-lan-ip>:3000` from the trusted LAN and look under **Dashboards** in the **Homelab** folder.

### Monitoring Troubleshooting

Check the monitoring services in the deployment checkout during an authorized SSH session on cato.

```bash
docker compose ps
```

Inspect logs:

```bash
docker compose logs prometheus
docker compose logs alertmanager
docker compose logs grafana
docker compose logs node_exporter
docker compose logs cadvisor
```

Prometheus is available on cato at `127.0.0.1:9090`. Use that address from the SSH session. If you have authorized SSH access to cato and its SSH configuration permits local forwarding for your account, run the tunnel command from the administration workstation. Then open `http://127.0.0.1:19090/targets` or `http://127.0.0.1:19090/alerts` in the browser.

```bash
ssh -N -o ExitOnForwardFailure=yes \
  -L 127.0.0.1:19090:127.0.0.1:9090 cato
```

After deployment, the following API calls check readiness and show the NAS, Proxmox, and Jellyfin targets, rule health, and active alerts. The JSON-filtering examples require `jq` on the machine where you run them.

```bash
prom=http://127.0.0.1:9090
curl -fsS "$prom/-/ready"
curl -fsS "$prom/api/v1/targets?state=active" |
  jq '.data.activeTargets[] | select(.labels.job | IN("nas-01-node", "pve-01-node", "jellyfin-http")) |
      {labels, health, lastScrape, lastError}'
curl -fsS "$prom/api/v1/rules" |
  jq '.data.groups[] | select(.name | IN("nas-backup", "proxmox-backup", "jellyfin-http")) |
      .rules[] | {name, health, state, lastError}'
curl -fsS "$prom/api/v1/alerts" |
  jq '.data.alerts[] | select(.labels.job | IN("nas-01-node", "pve-01-node", "jellyfin-http"))'
```

Query `up` to see which configured targets are being scraped successfully.

```bash
curl -fsSG "$prom/api/v1/query" --data-urlencode 'query=up'
```

Prometheus is configured to scrape five targets on cato, two on the Docker VM, one on the NAS, one on Proxmox, and three probes through Blackbox Exporter.

```text
cato            backend:8000, prometheus:9090, alertmanager:9093, node_exporter:9100, cadvisor:8080
vm-docker-01    192.168.188.21:9100, 192.168.188.21:8081
nas-01          192.168.188.11:9100
pve-01          192.168.188.10:9100
dns-01          192.168.188.12:53 (dns_external and dns_internal via blackbox_exporter:9115/probe)
jellyfin-01     http://192.168.188.13:8096/health (jellyfin_health via blackbox_exporter:9115/probe)
```

A healthy scrape reports `up = 1`. The NAS and Proxmox rules also require the sample to be at most 60 seconds old. If the NAS target is healthy and backup panels show **No data**, use these queries to compare the raw metrics with the recording-rule results.

```bash
prom_query() {
  curl -fsSG "$prom/api/v1/query" --data-urlencode "query=$1"
}

prom_query 'time() - timestamp(up{job="nas-01-node",instance="192.168.188.11:9100"})'
prom_query 'node_textfile_scrape_error{job="nas-01-node"}'
prom_query 'time() - node_textfile_mtime_seconds{job="nas-01-node",file="/var/lib/homelab-metrics/restic-nas-data.prom"}'
prom_query '{__name__=~"homelab_backup_last_(check_)?success_timestamp_seconds",job="nas-01-node"}'
prom_query '{__name__=~"nas:.*",job="nas-01-node"}'
```

Check the collector status and file age first. With a clean collector and a file younger than 180 seconds, compare the raw event timestamps with the recorded ages. A missing recording points to a missing or invalid input, or to a sample from an earlier scrape. A valid overdue age concerns the last recorded success. The metrics contain no latest-attempt outcome. See [Native Prometheus Alerting](docs/architecture.md#native-prometheus-alerting) for the diagnostic conditions and hold durations.

For Proxmox, compare the current scrape timestamp, collector state, raw gauges, and recordings.

```bash
prom_query 'timestamp(up{job="pve-01-node",instance="192.168.188.10:9100"})'
prom_query 'node_textfile_scrape_error{job="pve-01-node",instance="192.168.188.10:9100"}'
prom_query '{__name__=~"homelab_backup_last_.*",job="pve-01-node",instance="192.168.188.10:9100"}'
prom_query 'timestamp(homelab_backup_last_success_timestamp_seconds{job="pve-01-node",instance="192.168.188.10:9100"})'
prom_query '{__name__=~"pve:.*",job="pve-01-node",instance="192.168.188.10:9100"}'
```

Expect four gauges for each of `vm-100`, `vm-101`, `lxc-102` (`dns-01`), `lxc-103` (`jellyfin-01`), and `host-config`. Use `timestamp()` on each gauge separately to compare its sample timestamp with the scrape. Check for missing fields, invalid run status, and a reported success with missing or zero success timestamps. **Never recorded** represents a trusted zero historical success timestamp. Check time synchronization on both hosts if an event timestamp exceeds the scrape timestamp. The metrics files update when backups run, so an old modification time is expected between events.

VM and LXC backup alerts use the RP-02 threshold of seven days since successful backup validation completed. `ProxmoxVMBackupOverdue` identifies each backup by its `dataset` label. VM backups start weekly on Sunday at 04:30 Europe/Berlin. Daylight-saving changes and run duration can cause the threshold to be crossed before the next validation completes. Host configuration backups are change-based and their ages are informational. VM validation is VMA archive verification, and host configuration validation is a full Restic repository integrity check. A successful restore requires its own test. [Proxmox backup telemetry](docs/architecture.md#proxmox-backup-telemetry)

Production acceptance for the Jellyfin monitoring integration is pending. After rollout, use the same `prom_query` function on cato and verify the dashboard against the live recordings.

```bash
docker compose logs --since 10m blackbox_exporter
curl -fsS -i --max-time 7 http://192.168.188.13:8096/health
prom_query 'up{job="jellyfin-http"}'
prom_query '{__name__=~"jellyfin:http_.*|adguard:dns_probe_result"}'
prom_query '{__name__=~"homelab_backup_last_.*|pve:backup_.*",job="pve-01-node",dataset="lxc-103"}'
```

During healthy operation, expect a Jellyfin result of `1` and status `200`, both AdGuard results of `1`, four raw and four recorded backup gauges for LXC 103, and six populated panels in `jellyfin-01 Overview`.

For cato, query `node_textfile_scrape_error{job="node",instance="node_exporter:9100"}` and `{__name__=~"homelab_backup_last_.*",job="node",instance="node_exporter:9100"}`. Expect 16 gauges across four datasets. Local monitoring can point `CATO_METRICS_DIR` at a disposable directory. An empty directory shows **No data** for all four datasets. [Cato backup telemetry](docs/architecture.md#cato-backup-telemetry)

### Monitoring Validation

From the repository root, validate both Compose configurations and the deployment script syntax.

```bash
docker compose --env-file .env.example config --quiet
docker compose --env-file .env.example --profile monitoring config --quiet
bash -n scripts/deploy.sh
```

For Alertmanager syntax and receiver routing validation, use the isolated `amtool` step in the [CI workflow](.github/workflows/ci.yml) with the checked-in example.

For the Prometheus and Blackbox Exporter checks on Fedora with SELinux, use Bash to create and validate disposable copies.

```bash
(
  set -euo pipefail
  monitoring_tmp=$(mktemp -d)
  trap 'rm -rf -- "$monitoring_tmp"' EXIT
  cp -R monitoring/prometheus monitoring/blackbox "$monitoring_tmp/"

  blackbox_image="$(docker compose --env-file .env.example --profile monitoring config --images blackbox_exporter)"
  docker run --rm --network none --user 0:0 \
    -v "$monitoring_tmp/blackbox:/etc/blackbox_exporter:ro,Z" \
    "$blackbox_image" --config.file=/etc/blackbox_exporter/blackbox.yml --config.check

  promtool_docker() {
    docker run --rm --network none --user 0:0 --entrypoint /bin/promtool \
      -v "$monitoring_tmp/prometheus:/etc/prometheus:ro,Z" \
      prom/prometheus:v3.13.1 "$@"
  }

  promtool_docker check config /etc/prometheus/prometheus.yml
  promtool_docker check rules /etc/prometheus/rules/nas-backup.yml
  promtool_docker check rules /etc/prometheus/rules/proxmox-backup.yml
  promtool_docker check rules /etc/prometheus/rules/cato-backup.yml
  promtool_docker check rules /etc/prometheus/rules/operational.yml /etc/prometheus/rules/maintenance.yml
  promtool_docker check rules /etc/prometheus/rules/adguard-dns.yml
  promtool_docker check rules /etc/prometheus/rules/jellyfin-http.yml
  promtool_docker test rules /etc/prometheus/tests/nas-backup.test.yml
  promtool_docker test rules /etc/prometheus/tests/proxmox-backup.test.yml
  promtool_docker test rules /etc/prometheus/tests/cato-backup.test.yml
  promtool_docker test rules /etc/prometheus/tests/operational.test.yml /etc/prometheus/tests/maintenance.test.yml
  promtool_docker test rules /etc/prometheus/tests/adguard-dns.test.yml
  promtool_docker test rules /etc/prometheus/tests/jellyfin-http.test.yml
)
```

The container user override and private SELinux label apply only to the disposable validation environment. The repository and production mounts keep their existing settings. The Ubuntu GitHub Actions runner uses the repository directory as a read-only bind mount and the image's default user. Both workflows use `prom/prometheus:v3.13.1` and network-isolated validation containers. All rule suites use synthetic samples. [NAS tests](monitoring/prometheus/tests/nas-backup.test.yml) · [Proxmox tests](monitoring/prometheus/tests/proxmox-backup.test.yml) · [Cato tests](monitoring/prometheus/tests/cato-backup.test.yml)

## Local Development

### Requirements

- Python 3.12 or newer
- Node.js with npm
- Docker with Docker Compose

### Python Setup

From the repository root:

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --editable ".[dev]"
cd ..
```

### Database Configuration

Create a local environment file from the example:

```bash
cp .env.example .env
```

Update the values in `.env` with your local PostgreSQL password.

The `.env` file contains credentials and must not be committed to Git.

### Start PostgreSQL

From the repository root:

```bash
docker compose up -d postgres
```

Check the database container:

```bash
docker compose ps postgres
```

### Run Database Migrations

From the repository root, with the Python virtual environment active:

```bash
alembic -c backend/alembic.ini upgrade head
```

Alembic applies all database migrations required by the current application version.

### Run the API

From the repository root:

```bash
fastapi dev backend/src/internship_tracker/main.py
```

The API is available at:

- Health check: `http://127.0.0.1:8000/health`
- Interactive API documentation: `http://127.0.0.1:8000/docs`
- OpenAPI schema: `http://127.0.0.1:8000/openapi.json`

### Run the Frontend

With the backend running locally, install the frontend dependencies:

```bash
cd frontend
npm ci
```

Start the Vite development server:

```bash
npm run dev
```

The frontend uses relative `/api/*` requests. During development, the Vite dev server proxies these requests to the FastAPI backend and removes the `/api` prefix before forwarding them.

By default, API requests are forwarded to:

```text
http://127.0.0.1:8000
```

To use a different backend address, create `frontend/.env.local`:

```env
API_PROXY_TARGET=http://<backend-address>:8000
```

For example, when developing the frontend against a backend running on another trusted machine, set `API_PROXY_TARGET` to that machine's reachable address.

The local environment file is machine-specific and must not be committed to Git.

Validate frontend changes before committing:

```bash
npm run lint
npm run build
```

### Run Tests

From the repository root:

```bash
cd backend
python -m pytest -v
```

Run only the fast tests:

```bash
python -m pytest -m "not integration" -v
```

Run only the PostgreSQL integration test.

Start the PostgreSQL test database:

```bash
docker compose -f ../compose.yaml up -d --wait postgres_test
```

Then run the integration test:

```bash
python -m pytest -m integration -v
```

Stop and remove the isolated test database after the integration test:

```bash
docker compose -f ../compose.yaml stop postgres_test
docker compose -f ../compose.yaml rm -f postgres_test
```

## Current Limitations

- Authentication and multiple users are not supported.

## Documentation

- [Project Definition](docs/project.md)
- [Project Roadmap](docs/roadmap.md)
- [Architecture](docs/architecture.md)
- [Domain Model](docs/domain-model.md)

## License

A license has not yet been selected.
