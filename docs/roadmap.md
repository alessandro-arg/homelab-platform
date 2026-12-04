# Project Roadmap

## Phase 1: Backend Foundation - **Completed**

### Goal

Build the first working version of the Internship Application Tracker backend.

The backend provides a documented REST API that manages internship applications in memory. This phase established a clean Python project structure, request validation, error handling, dependency injection, and automated tests.

Persistent database storage is not included in this phase.

### Completed Deliverables

- A structured Python backend project
- A FastAPI application that starts locally
- A health-check endpoint
- An endpoint to create an internship application
- An endpoint to list all internship applications
- An endpoint to retrieve one internship application
- An endpoint to update an internship application
- An endpoint to delete an internship application
- Request and response validation
- HTTP `404` handling for unknown applications
- An isolated in-memory repository for automated tests
- Automated model and API tests
- Interactive OpenAPI documentation through Swagger
- Documentation explaining how to install, run, test, and use the backend locally

### Definition of Done

- [x] The FastAPI application starts locally without errors
- [x] `GET /health` returns HTTP `200`
- [x] An internship application can be created
- [x] All existing internship applications can be listed
- [x] A single application can be retrieved by its identifier
- [x] An existing application can be updated
- [x] An existing application can be deleted
- [x] Invalid request data produces a clear client error
- [x] Requesting an unknown application produces HTTP `404`
- [x] Application data remains available while the process is running
- [x] Automated tests verify the main API operations
- [x] All automated tests pass
- [x] The complete CRUD flow has been verified manually through Swagger
- [x] The local setup and start commands are documented

### Phase 1 Result

Phase 1 was completed with:

- A working in-memory CRUD API
- Six available HTTP endpoints
- Domain validation using Pydantic
- Repository dependency injection
- Automated test isolation
- 15 passing tests

Application data is intentionally temporary and is deleted when the backend process stops.

## Phase 2: Persistent Storage - **Completed**

### Goal

Replace the temporary in-memory application storage with PostgreSQL while preserving the existing API behavior.

This phase introduced database configuration, SQLAlchemy models, Alembic migrations, a database-backed repository, and automated PostgreSQL integration testing.

### Technical Direction

- PostgreSQL as the relational database
- SQLAlchemy for database access
- Psycopg as the PostgreSQL driver
- Alembic for database migrations
- Environment variables for database configuration
- Separate API models and database models
- Repository-based separation between HTTP and database logic
- Isolated database integration tests

### Completed Deliverables

- A repository contract independent of the storage implementation
- A retained in-memory repository for fast isolated API tests
- Database engine and session configuration
- A SQLAlchemy application table model
- Alembic database migrations
- An initial Alembic migration
- A PostgreSQL-backed application repository
- FastAPI database-session dependency injection
- Persistent CRUD operations
- An isolated PostgreSQL service for integration testing
- Automated PostgreSQL integration testing
- Local database setup and migration documentation

### Definition of Done

- [x] PostgreSQL can be configured without hard-coded credentials
- [x] The database schema can be created from an empty database using Alembic
- [x] All CRUD endpoints store and retrieve data through PostgreSQL
- [x] Existing endpoint paths and response formats remain unchanged
- [x] Application data remains available after restarting the backend
- [x] Unknown application IDs still return HTTP 404
- [x] Tests use isolated database state
- [x] Existing validation behavior remains unchanged
- [x] All automated tests pass
- [x] The persistent CRUD flow is verified manually through Swagger
- [x] Database setup, migrations, and local development commands are documented

### Phase 2 Result

- PostgreSQL-backed persistent application storage
- SQLAlchemy ORM models and repository implementation
- Alembic-managed database schema migrations
- Environment-based database configuration
- FastAPI database-session dependency injection
- Separate fast and PostgreSQL integration test layers
- 30 passing automated tests
- Verified persistence across backend restarts

The API contract established in Phase 1 remains unchanged while application data is now stored persistently in PostgreSQL.

## Phase 3: Containerization - **Completed**

### Goal

Containerize the FastAPI backend and run the complete application stack with Docker Compose.

FastAPI and PostgreSQL should run as separate containers and communicate through the Docker Compose network. The containerized setup must preserve the existing API behavior and PostgreSQL persistence established in Phase 2.

### Completed Deliverables

- A Docker image for the FastAPI backend
- A backend service added to `compose.yaml`
- Container-specific database configuration using the PostgreSQL Compose service name
- Docker Compose networking between FastAPI and PostgreSQL
- Database migrations that can be executed against the containerized PostgreSQL service
- Startup ordering and health checks for the application stack
- Persistent PostgreSQL storage through the existing Docker volume
- Automated validation of the containerized backend
- Manual verification of CRUD operations through the containerized API
- Documentation for building, starting, stopping, inspecting, and rebuilding the containerized stack

### Definition of Done

- [x] The FastAPI backend image builds successfully
- [x] The FastAPI backend starts successfully as a Docker Compose service
- [x] PostgreSQL starts successfully as a Docker Compose service
- [x] FastAPI connects to PostgreSQL through the Docker Compose network
- [x] The backend does not depend on `localhost` for communication with PostgreSQL inside containers
- [x] Alembic migrations can initialize an empty containerized PostgreSQL database
- [x] `GET /health` returns HTTP `200` through the exposed backend container port
- [x] All CRUD endpoints work while FastAPI and PostgreSQL are containerized
- [x] Application data remains available after restarting the backend container
- [x] PostgreSQL data remains available after recreating the PostgreSQL container
- [x] Existing automated tests continue to pass
- [x] Container-specific automated validation passes
- [x] The complete containerized workflow has been verified manually
- [x] Build, startup, shutdown, migration, testing, and troubleshooting commands are documented

### Phase 3 Result

Phase 3 was completed with:

- A Docker image for the FastAPI backend
- Docker Compose orchestration for FastAPI and PostgreSQL
- Internal Compose networking using postgres:5432
- Automatic Alembic migrations before backend startup
- PostgreSQL and FastAPI container health checks
- Startup dependencies based on service health and migration completion
- Persistent PostgreSQL storage through the postgres_data named volume
- An optional isolated PostgreSQL test service
- Automated container smoke validation
- 30 passing fast tests
- 1 passing PostgreSQL integration test
- Verified CRUD operations through the containerized API
- Verified persistence across backend restarts and PostgreSQL container recreation
- Verified initialization from an empty PostgreSQL volume

The complete application backend can now be built and started with Docker Compose while preserving the API behavior and persistent storage established in the previous phases.

## Phase 4: Raspberry Pi Deployment - **Completed**

### Goal

Deploy the existing containerized FastAPI and PostgreSQL application stack to the Raspberry Pi and operate it reliably as a persistent service on the local network.

The deployment should preserve the container architecture established in Phase 3, keep credentials outside Git, expose only the services that actually need LAN access, survive normal container and Raspberry Pi restarts, and provide documented procedures for deployment and basic operation.

### Completed Deliverables

- Raspberry Pi prepared to run Docker workloads
- Docker Engine and Docker Compose available on the Raspberry Pi
- Application repository deployed to the Raspberry Pi
- Deployment-specific environment configuration stored outside Git
- FastAPI, migration, and PostgreSQL services running on the Raspberry Pi
- PostgreSQL accessible only where required by the application stack
- FastAPI accessible from the trusted local network
- Successful container operation on the Raspberry Pi architecture
- Persistent PostgreSQL storage on the Raspberry Pi
- Reliable application recovery after Raspberry Pi restart
- Manual deployment and update workflow
- Deployment validation from another machine on the local network
- Raspberry Pi deployment and operational documentation

### Definition of Done

- [x] Docker Engine and Docker Compose run successfully on the Raspberry Pi
- [x] The repository can be deployed to the Raspberry Pi from a clean checkout
- [x] Deployment credentials and secrets are not committed to Git
- [x] The complete application stack builds and starts successfully on the Raspberry Pi
- [x] PostgreSQL becomes healthy before migrations run
- [x] Alembic migrations complete successfully before the backend starts
- [x] The FastAPI backend becomes healthy
- [x] The API can be reached from the Fedora development machine over the trusted LAN
- [x] PostgreSQL is not unnecessarily exposed to the local network
- [x] `GET /health` returns HTTP 200 from another LAN machine
- [x] Application CRUD operations work through the Raspberry Pi deployment
- [x] Application data persists after container restart
- [x] Application data persists after Raspberry Pi reboot
- [x] The application stack returns to a healthy state after a Raspberry Pi reboot
- [x] Logs and container status can be inspected on the Raspberry Pi
- [x] A manual application update/redeployment procedure has been verified
- [x] Raspberry Pi deployment, operation, and troubleshooting are documented

### Phase 4 Result

Phase 4 was completed with:

- Docker Engine and Docker Compose running on the ARM64 Raspberry Pi
- The application deployed from Git to `/opt/homelab-platform`
- Deployment credentials stored in an untracked `.env` file
- Native ARM64 backend container images
- FastAPI exposed to the trusted local network
- PostgreSQL restricted to the Raspberry Pi loopback interface
- Automatic PostgreSQL health checking before migrations
- Automatic Alembic migrations before normal backend startup
- A persistent PostgreSQL named volume
- Docker restart policies for the long-running `backend` and `postgres` services
- Verified complete CRUD operations over the local network
- Verified application persistence across backend restarts
- Verified application persistence across a Raspberry Pi reboot
- Verified automatic service recovery after a Raspberry Pi reboot
- Verified manual Git pull and Docker Compose redeployment workflow
- Raspberry Pi deployment and operational documentation

The application backend now runs as a persistent self-hosted service on the Raspberry Pi while remaining accessible from trusted devices on the local network.

## Phase 5: Automation and CI/CD - **Completed**

### Goal

Automate validation and deployment of the existing application using GitHub Actions.

Pull requests and changes to `main` should be validated automatically before deployment. Successfully validated changes merged into `main` should be deployed to the Raspberry Pi without requiring the normal manual update procedure.

The automated workflow must preserve the application architecture, persistent PostgreSQL data, deployment-specific configuration, and migration behavior established in the previous phases.

### Technical Direction

- GitHub Actions for continuous integration
- GitHub-hosted runners for pull request and application validation
- Automated fast and PostgreSQL integration tests
- Automated Docker Compose and container smoke validation
- GitHub-hosted deployment jobs connecting securely to the Raspberry Pi through Tailscale
- Ephemeral Tailscale connectivity for deployment jobs
- Deployment only from trusted changes on `main`
- Existing Docker Compose deployment architecture retained
- Existing Raspberry Pi `.env` retained outside Git
- Existing manual deployment procedure retained as a fallback

### Deliverables

- GitHub Actions continuous integration workflow
- Automatic fast test execution
- Automatic PostgreSQL integration test execution
- Automatic Docker Compose configuration validation
- Automatic container smoke validation
- CI execution for pull requests
- CI execution for changes to `main`
- Secure GitHub Actions connectivity to the Raspberry Pi through Tailscale
- Automatic deployment of successfully validated `main` changes
- Automatic Alembic migration execution through the existing migration service
- Post-deployment application health validation
- Protection against deployment after failed validation
- Documented CI/CD architecture and operating procedure
- Documented manual deployment fallback procedure

### Non-Goals

- Kubernetes
- Container registry-based deployment
- Multi-architecture image publishing
- Infrastructure as Code
- Zero-downtime or blue-green deployment
- Automatic rollback
- External secret-management systems
- Monitoring and dashboards
- Automated database backups
- Public Internet exposure

### Definition of Done

- [x] Pull requests automatically trigger CI
- [x] Pushes to `main` automatically trigger CI
- [x] Fast tests run successfully in GitHub Actions
- [x] PostgreSQL integration tests run successfully in GitHub Actions
- [x] Docker Compose configuration is validated automatically
- [x] The containerized application is automatically smoke-tested
- [x] Failed validation produces a failed GitHub check
- [x] Failed validation does not trigger Raspberry Pi deployment
- [x] GitHub Actions can securely reach the Raspberry Pi through Tailscale
- [x] Deployment connectivity does not require a persistent GitHub Actions runner on the Raspberry Pi
- [x] Successfully validated changes to `main` automatically update the Raspberry Pi deployment
- [x] Deployment preserves the existing Raspberry Pi `.env` configuration
- [x] Alembic migrations complete successfully during automated deployment
- [x] The backend becomes healthy after automated deployment
- [x] `GET /health` returns HTTP `200` after automated deployment
- [x] PostgreSQL application data survives automated deployment
- [x] The manual deployment procedure remains available as a fallback
- [x] CI/CD setup, operation, and troubleshooting are documented

### Phase 5 Result

Phase 5 was completed with:

- GitHub Actions validation for pull requests and pushes to `main`
- Automated fast Python tests
- Automated PostgreSQL integration testing
- Automated Docker Compose configuration validation
- Automated container smoke testing
- Deployment blocked when validation fails
- Secure Raspberry Pi connectivity through ephemeral Tailscale GitHub Actions nodes
- OpenID Connect workload identity for Tailscale authentication
- Normal OpenSSH deployment over the encrypted Tailscale network
- Dedicated SSH deployment credentials and strict host-key verification
- Automatic deployment of validated `main` commits
- Exact Git commit verification before deployment
- Fast-forward-only Raspberry Pi repository updates
- Automatic Docker Compose rebuild and deployment
- Automatic Alembic migration verification
- Automatic backend health and API validation
- Preserved Raspberry Pi deployment configuration
- Verified PostgreSQL persistence across automated redeployment
- Verified repeatable deployment of the same commit
- Retained manual deployment fallback procedure

The application now has a complete CI/CD path from pull-request validation through automatic deployment to the Raspberry Pi.

Untrusted pull-request code runs only on GitHub-hosted runners and cannot access the deployment path. Successfully validated changes merged into `main` are deployed through temporary Tailscale connectivity without requiring a persistent self-hosted GitHub Actions runner on the Raspberry Pi.

## Phase 6: Monitoring and Homelab Dashboard - **Completed**

### Goal

Add lightweight monitoring and operational visibility to the Raspberry Pi deployment.

The monitoring system should collect host, container, and FastAPI application metrics, retain recent metrics over time, and provide a Grafana dashboard for inspecting the health and behavior of the homelab platform.

The existing `/health` endpoint remains responsible for simple service health checking, while metrics provide historical operational visibility.

### Technical Direction

- Prometheus for metrics collection and time-series storage
- Grafana for dashboards and visualization
- node_exporter for Raspberry Pi host metrics
- cAdvisor for Docker container resource metrics
- Prometheus-compatible FastAPI application metrics exposed through `/metrics`
- Docker Compose for monitoring service orchestration
- A dedicated Compose monitoring profile
- Monitoring enabled on the Raspberry Pi through deployment-specific configuration
- Internal Docker networking between monitoring components
- Grafana exposed only to the trusted local network
- Prometheus and exporter endpoints not unnecessarily exposed to the LAN
- Persistent Docker volumes for Prometheus and Grafana data
- Bounded Prometheus retention appropriate for the Raspberry Pi
- Version-controlled Prometheus and Grafana configuration
- Grafana credentials supplied through deployment-specific configuration outside Git
- Existing application health checks and deployment architecture retained

### Deliverables

- Prometheus service
- Grafana service
- node_exporter service
- cAdvisor service
- FastAPI `/metrics` endpoint
- Prometheus scrape configuration for application, host, container, and Prometheus metrics
- Persistent Prometheus metric storage
- Persistent Grafana storage
- Provisioned Grafana Prometheus data source
- Version-controlled homelab Grafana dashboard
- Raspberry Pi host metrics including CPU, memory, disk, load, uptime, and network activity
- Docker container CPU, memory, and network metrics
- FastAPI request count, status, and latency metrics
- Monitoring deployment through the existing Docker Compose workflow
- Documentation for starting, inspecting, operating, and troubleshooting monitoring

### Non-Goals

- Kubernetes
- Loki or centralized log aggregation
- Elasticsearch
- OpenTelemetry
- Distributed tracing
- Alertmanager, automated alert delivery, and centralized notification management
- Long-term remote metrics storage
- High-availability monitoring
- Deep PostgreSQL monitoring or postgres_exporter
- A custom monitoring frontend
- Public Internet exposure of monitoring services

### Definition of Done

- [x] FastAPI exposes Prometheus-compatible metrics through `/metrics`
- [x] Existing `/health` behavior remains unchanged
- [x] Existing backend tests continue to pass
- [x] Prometheus starts successfully through Docker Compose
- [x] Grafana starts successfully through Docker Compose
- [x] node_exporter exposes Raspberry Pi host metrics
- [x] cAdvisor exposes Docker container metrics
- [x] Prometheus successfully scrapes the FastAPI backend
- [x] Prometheus successfully scrapes node_exporter
- [x] Prometheus successfully scrapes cAdvisor
- [x] Prometheus successfully monitors itself
- [x] Grafana uses Prometheus as its configured data source
- [x] Grafana displays Raspberry Pi host metrics
- [x] Grafana displays Docker container metrics
- [x] Grafana displays FastAPI request and latency metrics
- [x] Grafana credentials are not committed to Git
- [x] Prometheus metric data survives container recreation
- [x] Grafana configuration and data survive container recreation
- [x] Monitoring services recover after a Raspberry Pi reboot
- [x] Only required monitoring interfaces are exposed to the trusted LAN
- [x] Existing PostgreSQL application data remains unaffected
- [x] Existing CI/CD deployment remains functional
- [x] Raspberry Pi monitoring resource usage is measured and documented
- [x] Monitoring architecture, operation, and troubleshooting are documented

### Phase 6 Result

Phase 6 was completed with:

- Prometheus metrics collection and bounded local time-series storage
- FastAPI Prometheus metrics exposed through `/metrics`
- Health-check and metrics traffic excluded from application request statistics
- Raspberry Pi host metrics collected through node_exporter
- Docker container CPU, memory, and network metrics collected through cAdvisor
- Prometheus self-monitoring
- Grafana visualization available on the trusted local network
- Provisioned Prometheus Grafana data source
- Version-controlled Grafana dashboard provisioning
- Version-controlled `Homelab Overview` dashboard using the Grafana V2 resource schema
- Host CPU, memory, load, disk usage, and uptime visualization
- Container CPU, memory, and network visualization
- FastAPI request rate, status, latency, and process-memory visualization
- Prometheus time retention of `7d` and size retention of `1GB`
- Persistent Prometheus and Grafana Docker volumes
- Monitoring services isolated from unnecessary LAN exposure
- Prometheus configuration loaded through the existing deployment restart and readiness check
- Monitoring-aware CI validation
- Automatic deployment of the monitoring stack to the Raspberry Pi
- Verified Prometheus and Grafana persistence across container recreation
- Verified recovery of the original cato monitoring stack after a Raspberry Pi reboot
- Verified that the four original cato scrape targets returned `up = 1` after reboot

A point-in-time Raspberry Pi resource measurement showed approximately 348 MiB of memory used by the monitoring services:

- Grafana: approximately 176 MiB
- Prometheus: approximately 101 MiB
- cAdvisor: approximately 62 MiB
- node_exporter: approximately 9 MiB

At the same measurement point, the monitoring containers used approximately 10% aggregate Docker CPU, primarily from cAdvisor. These values are operational snapshots rather than fixed resource limits.

The monitoring stack provides historical visibility into the host, containers, and FastAPI application while preserving the existing `/health` endpoint for simple liveness checks.

Prometheus, node_exporter, and cAdvisor remain unavailable directly from the trusted LAN. Grafana is the primary monitoring interface exposed to LAN clients.

The original cato monitoring services and `Homelab Overview` dashboard recovered after that reboot without manual intervention.

### NAS Monitoring Follow-up

The NAS monitoring integration and native Prometheus alert evaluation are implemented and independently validated locally. This follow-up adds the `nas-01-node` scrape job, the provisioned `nas-01 Overview` dashboard, and a `nas-backup` rule group with five recording rules and six alerts. Compose mounts the rule directory read-only, and the existing deployment restart loads the rules. The container-validation job includes the permanent synthetic rule tests.

The [Monitoring Architecture](architecture.md#monitoring-architecture) and [Monitoring Validation](architecture.md#monitoring-validation) sections describe the integration and its local validation evidence. Automated notifications and centralized notification management remain future work.

#### Production Acceptance

- [x] Pass the GitHub Actions validation for the NAS integration.
- [x] Deploy through the existing CI/CD workflow.
- [x] Verify the live NAS scrape, recording metrics, and alert rule evaluation on cato.
- [x] Verify healthy values and filesystem display names in `nas-01 Overview`.
- [x] Verify that `Homelab Overview` and `vm-docker-01 Overview` continue to work after deployment.

The NAS monitoring integration was successfully deployed through pull request #48 (`0193a94`) and verified in production on December 3, 2026.

All seven configured Prometheus scrape targets were healthy. All five recording rules returned valid live metrics, and all six alerting rules reported healthy evaluation with no active NAS alerts.

All three provisioned Grafana dashboards were verified successfully, including the NAS system and backup telemetry and the System SSD and Data HDD filesystem display names.

The integration is complete. Automated notification delivery remains future work.

### Proxmox Monitoring Follow-up

The platform adds native monitoring of `pve-01` as its eighth Prometheus target, seven recordings and five alerts in the `proxmox-backup` group, and the provisioned `pve-01 Overview` dashboard. Permanent synthetic tests run alongside the NAS suite in CI. The dashboard covers the Proxmox host and all three backup datasets. [Monitoring architecture](architecture.md#proxmox-backup-telemetry) · [Local validation](../README.md#monitoring-validation)

#### Production Acceptance — **Completed**

- [x] Pass GitHub Actions validation for the Proxmox integration.
- [x] Deploy through the existing CI/CD workflow.
- [x] Verify all eight live targets, the twelve Proxmox backup gauges, and a clean collector on cato.
- [x] Verify the Proxmox recordings and healthy rule evaluation, and review any active alerts against the live telemetry.
- [x] Verify `pve-01 Overview` in the **Homelab** folder, including filesystem display names and the physical disk and uplink graphs.
- [x] Verify `Homelab Overview`, `vm-docker-01 Overview`, and `nas-01 Overview` continue working.

Production acceptance was completed on December 4, 2026, following the successful deployment of PR #51 (`16be82a`).

Production verification confirmed:

- All eight Prometheus scrape targets are healthy without scrape errors.
- All twelve Proxmox backup gauges and seventeen recording time series are present.
- All three backup datasets report successful runs and successful validation.
- All twelve Proxmox rules and eleven existing NAS rules evaluate successfully.
- All eleven alerting rules are inactive, with no active alerts.
- All four provisioned Grafana dashboards were manually verified.
- Application health, Prometheus readiness, and backend dependency compatibility checks passed.

During CI validation, an upstream dependency compatibility issue between FastAPI and OpenTelemetry was identified and resolved by pinning the previously verified compatible versions. All subsequent CI checks and production deployment succeeded.

The Proxmox monitoring integration is complete. Automated notification delivery, Fedora pull-backup monitoring, Proxmox thin-pool capacity monitoring, and comprehensive backend dependency locking remain outside the scope of this integration.

## Phase 7: Frontend Application UI - **Completed**

### Goal

Build a small, polished frontend for the Internship Application Tracker so the application can be used through a normal web interface instead of primarily through Swagger or direct API requests.

The frontend should run as part of the existing Raspberry Pi Docker Compose deployment and be accessible from trusted LAN devices.

The browser should use a single frontend entry point. API requests should be proxied from the frontend service to the FastAPI backend through the internal Docker network rather than requiring clients to communicate with the backend directly.

The phase should remain intentionally focused. The goal is to make the existing application practical to use while gaining more experience with Docker Compose, container networking, reverse proxying, deployment, and frontend operations.

### Technical Direction

- React with TypeScript for the frontend application
- Vite for frontend development and production builds
- Frontend hosted on the Raspberry Pi as a Docker container
- Multi-stage frontend container build
- Unprivileged Nginx for serving the production frontend and reverse proxying API requests
- Reverse proxy from `/api/*` requests to the FastAPI backend through the Docker network
- A single trusted-LAN frontend entry point for normal application use
- FastAPI restricted to the Raspberry Pi loopback interface after frontend proxying is verified
- Existing FastAPI backend retained as the application API
- Existing PostgreSQL storage retained unchanged
- Existing Docker Compose deployment architecture extended with the frontend service
- Existing GitHub Actions CI/CD pipeline extended to validate and deploy the frontend
- Existing cAdvisor monitoring used to provide container-level visibility for the frontend
- Responsive interface suitable for desktop and smaller screens
- No public Internet exposure

### Deliverables

- React and TypeScript frontend application
- Vite-based frontend development and build configuration
- Application overview with useful application counts
- Application list
- Application status display
- Status filtering
- Create-application interface
- Edit-application interface
- Delete-application workflow with confirmation
- Loading state
- Empty state
- API error handling
- Responsive application layout
- Production frontend Docker image
- Frontend service in Docker Compose
- Internal frontend-to-backend Docker networking
- Reverse proxy for frontend API requests
- Trusted-LAN frontend access
- Unprivileged Nginx production runtime
- Direct backend LAN exposure removed
- Polished frontend visual design and interaction styling
- Frontend build validation in CI
- Automatic frontend deployment through the existing deployment workflow
- Frontend container health check
- Post-deployment frontend availability validation
- Documentation for frontend architecture, development, deployment, and operation

### Non-Goals

- Kubernetes
- Public Internet exposure
- User accounts or multi-user support
- Authentication or authorization
- Tailscale remote application access
- Internet-facing TLS termination
- Server-side rendering
- Next.js or another full-stack frontend framework
- A separate frontend backend or API layer
- Replacing the existing FastAPI API
- Replacing PostgreSQL
- Complex frontend state-management frameworks unless demonstrated necessary
- Advanced analytics or reporting
- Notifications
- File uploads
- Complex search
- Pagination unless application scale demonstrates a need
- A large design system or extensive animation framework

### Definition of Done

- [x] React and TypeScript frontend is implemented with Vite
- [x] Frontend visual design and interaction polish are completed
- [x] Frontend can retrieve and display applications from FastAPI
- [x] Application overview displays useful status counts
- [x] Applications can be filtered by status
- [x] Applications can be created through the frontend
- [x] Applications can be edited through the frontend
- [x] Applications can be deleted through the frontend with confirmation
- [x] Loading, empty, and API-error states are handled
- [x] Frontend is usable on desktop and smaller screens
- [x] Frontend has a reproducible production Docker image
- [x] Frontend runs through the existing Docker Compose project
- [x] Frontend proxies API requests to FastAPI through the internal Docker network
- [x] Normal browser use requires only the frontend LAN entry point
- [x] Direct backend LAN exposure is removed after frontend proxying is verified
- [x] Existing backend and PostgreSQL behavior remains unchanged
- [x] Existing backend and integration tests continue to pass
- [x] Existing monitoring remains functional
- [x] Frontend container is visible through the existing container monitoring
- [x] CI validates the frontend production build
- [x] CI validates the frontend production container
- [x] Frontend container reports healthy through Docker Compose
- [x] Automated deployment verifies the frontend is reachable after deployment
- [x] Successfully validated frontend changes deploy automatically to the Raspberry Pi
- [x] Frontend and backend recover automatically after a Raspberry Pi reboot
- [x] PostgreSQL application data remains unaffected by frontend deployment
- [x] Frontend architecture, development, deployment, and operation are documented
- [x] No public Internet exposure is introduced

## Phase 8: Network Security and Private Remote Access - **Completed**

### Goal

Understand, verify, and strengthen the network security boundaries of the Raspberry Pi deployment, then provide secure remote access to the Internship Application Tracker through Tailscale without exposing the application publicly to the Internet.

The phase should begin with observation rather than configuration changes. Existing host listeners, Docker-published ports, Docker-internal communication, LAN exposure, Tailscale connectivity, firewall state, and router exposure should be inspected and understood before deciding which security changes are necessary.

The final architecture should preserve trusted LAN access while allowing authorized Tailscale devices to reach the frontend remotely. FastAPI, PostgreSQL, Prometheus, and exporter services should remain unavailable as normal client-facing services.

The phase should also improve practical understanding of Linux networking, Docker Compose networking, service discovery, port publishing, network boundaries, private remote access, and least-privilege access control.

### Technical Direction

- Audit-first approach before making network or firewall changes
- Linux socket and network-interface inspection on the Raspberry Pi
- Docker Compose network and published-port inspection
- Docker DNS and service-name resolution verification
- Explicit documentation of container, host, LAN, Tailscale, and Internet network boundaries
- Existing frontend retained as the normal application entry point
- FastAPI retained as an internal application service
- PostgreSQL retained as an internal data service
- Prometheus and monitoring exporters retained without unnecessary client exposure
- Review of Docker network segmentation where it provides meaningful isolation
- Review and intentional configuration of Raspberry Pi host firewall behavior
- Verification that the home router does not provide unintended public ingress
- Tailscale for trusted remote application access
- Private Tailscale HTTPS access where appropriate
- Least-privilege Tailscale authorization for trusted users and devices
- Existing GitHub Actions deployment connectivity through Tailscale retained
- No public Internet application exposure

### Deliverables

- Raspberry Pi network-interface inventory
- Raspberry Pi listening-port inventory
- Docker published-port inventory
- Docker-internal service communication map
- Service exposure matrix covering loopback, LAN, Tailscale, and public Internet access
- Verified Docker DNS and service-name communication
- Documented frontend-to-backend and backend-to-PostgreSQL network paths
- Review of unnecessary container-to-container connectivity
- Docker network segmentation where justified by the audit
- Raspberry Pi firewall review and intentional configuration
- Home-router public-exposure verification
- Tailscale configuration review
- Private remote access to the frontend from trusted Tailscale devices
- Tailscale access-control review and least-privilege authorization
- Manual positive and negative network-access tests
- Verification that existing CI/CD deployment through Tailscale remains functional
- Updated network and security architecture documentation
- Network-security troubleshooting and verification documentation

### Non-Goals

- Public Internet application exposure
- Router port forwarding for the application
- Tailscale Funnel
- Public portfolio hosting
- Kubernetes
- Cloudflare Tunnel or another public ingress tunnel
- Traefik or another general-purpose ingress platform
- Application user accounts
- Application authentication or authorization
- Centralized logging
- Distributed tracing
- Automated backups
- External secret-management platforms
- Replacing Docker Compose
- Replacing the existing frontend reverse proxy architecture

### Definition of Done

- [x] Raspberry Pi network interfaces are inspected and understood
- [x] Host listening TCP and UDP ports are inventoried
- [x] Every Docker-published host port is identified and understood
- [x] Docker-internal-only service ports are identified
- [x] LAN-accessible services are explicitly documented
- [x] Loopback-only services are verified to remain inaccessible from another LAN machine
- [x] Docker DNS and service-name resolution are manually verified
- [x] Required container-to-container communication paths are documented
- [x] Unnecessary container communication is reduced where practical
- [x] Docker network segmentation is evaluated and implemented where it provides meaningful isolation
- [x] Raspberry Pi firewall state is reviewed and intentionally configured
- [x] Home-router configuration is checked for unintended application port forwarding
- [x] No application or monitoring service is unintentionally exposed to the public Internet
- [x] Tailscale configuration and existing deployment connectivity are reviewed
- [x] A trusted remote Tailscale device can securely reach the frontend
- [x] Remote application access does not require router port forwarding
- [x] Tailscale authorization is restricted appropriately for trusted access
- [x] FastAPI remains unavailable as a normal LAN or remote client-facing service
- [x] PostgreSQL remains unavailable to LAN and remote clients
- [x] Prometheus and monitoring exporters remain unavailable to normal LAN and remote clients
- [x] Existing trusted-LAN frontend access continues to work
- [x] Existing Grafana trusted-LAN access continues to work
- [x] Existing GitHub Actions deployment through Tailscale continues to work
- [x] Existing application and integration tests continue to pass
- [x] Existing monitoring remains functional
- [x] PostgreSQL application data remains unaffected
- [x] Positive and negative network-access cases are manually verified
- [x] Network security, private remote access, and troubleshooting procedures are documented

### Phase 8 Result

Phase 8 has established:

- Audited Raspberry Pi interfaces, listening sockets, Docker ports, and network boundaries
- Explicit Docker Compose segmentation across application, data, monitoring, and test networks
- Verified removal of unnecessary frontend-to-database and frontend-to-monitoring connectivity
- UFW deny-by-default host firewall policy
- Key-only OpenSSH administration with password and root SSH login disabled
- Unnecessary Avahi/mDNS service disabled
- Trusted-LAN frontend and Grafana access preserved
- FastAPI, PostgreSQL, and Prometheus retained as loopback-only host services
- Private Tailscale Serve HTTPS access to the application
- Verified remote application access from trusted devices outside the home LAN
- Verified failure of the private application URL without Tailscale connectivity
- Least-privilege Tailscale grants for frontend access, Fedora SSH administration, and GitHub Actions deployment
- Verified absence of router port forwarding or public application ingress

Phase 8 is complete. The Raspberry Pi now has documented and verified network boundaries, segmented Docker networking, hardened host access, private remote application access through Tailscale, and least-privilege authorization without introducing public Internet exposure.

## Phase 9A: Domain Improvements and Rejection Tracking - **Completed**

### Goal

Improve the Internship Application Tracker domain model so that rejected applications can contain useful structured rejection information instead of relying only on generic notes.

The tracker should record rejection information only when it is explicitly known. It must never infer or fabricate a rejection reason.

This phase should introduce the smallest useful domain change that supports better application tracking now and provides reliable data for future application analytics.

### Technical Direction

- Add a structured rejection-reason domain value
- Keep rejection information optional for backwards compatibility
- Preserve all existing production application records
- Use a new Alembic migration for database schema changes
- Keep the existing Pydantic, repository, SQLAlchemy, and FastAPI architecture
- Update both the in-memory and PostgreSQL repository implementations
- Keep the frontend TypeScript contract aligned with the backend API
- Show rejection-specific form controls only when an application is rejected
- Validate rejection metadata in the backend rather than relying only on frontend behavior
- Extend automated tests to cover rejection tracking
- Avoid introducing new dependencies unless clearly justified

### Rejection Reason Model

The implemented rejection-reason values are deliberately small in number:

- `no_reason_provided`
- `position_filled`
- `experience_or_qualifications`
- `location`
- `language`
- `salary_or_conditions`
- `timing`
- `other`

A rejection reason is optional and nullable. A non-null rejection reason is allowed only when status is `rejected`.

This distinction is intentional:

- a non-rejected application must have no structured rejection reason
- a rejected application with `no_reason_provided` explicitly records that the company gave no reason
- a rejected application with a null or absent structured rejection reason has no reason currently recorded; it may represent legacy data or an application that has not yet been updated

Existing rejected applications must not automatically be assigned a rejection reason during migration.

### Deliverables

- Rejection-reason domain enum/value
- Optional rejection-reason field in the application API model
- Backend validation between application status and rejection reason
- SQLAlchemy model support for rejection reason
- PostgreSQL constraints for allowed rejection-reason values and status/reason consistency
- New backwards-compatible Alembic migration
- In-memory repository support
- PostgreSQL repository support
- API create, list, retrieve, and update support
- Updated frontend application types
- Conditional rejection-reason input in the shared application form
- Rejection-reason display for rejected applications where available
- Automated model tests for valid and invalid rejection metadata
- Repository tests for rejection-reason persistence
- API tests for rejection tracking
- PostgreSQL integration coverage for the migrated field
- Updated documentation for the final rejection-tracking behavior

### Non-Goals

- Application analytics API
- Analytics dashboard or charts
- Status-history tracking
- Automatic status-transition timestamps
- Rejection-date tracking
- Separate rejection-notes field
- Automatically interpreting existing application notes
- AI-based rejection classification
- German/English localization
- Authentication or authorization
- Infrastructure changes
- Monitoring or logging changes
- Kubernetes or other orchestration changes

The existing general `notes` field remains available for free-form rejection details when needed.

Status history and rejection dates may be reconsidered later if real product requirements justify the additional domain and database complexity.

### Definition of Done

- [x] A structured rejection reason can be stored for a rejected application
- [x] Rejection reasons use a defined set of supported values
- [x] A rejected application may explicitly record that no rejection reason was provided
- [x] A rejected application may remain without structured rejection metadata for legacy or incomplete data
- [x] A rejection reason cannot remain attached to an application whose status is not rejected
- [x] Existing production application rows remain valid after the migration
- [x] Existing rejected applications are not assigned fabricated rejection reasons
- [x] The database schema change is implemented through a new Alembic migration
- [x] The migration upgrades an existing PostgreSQL database without deleting application data
- [x] The in-memory repository preserves rejection information
- [x] The PostgreSQL repository preserves rejection information
- [x] POST application requests support rejection information
- [x] PUT application requests support rejection information
- [x] GET application responses return rejection information
- [x] Existing CRUD behavior remains functional
- [x] Frontend TypeScript types match the backend API contract
- [x] The application form exposes rejection information only when appropriate
- [x] Rejection information is displayed clearly where available
- [x] Backend model tests cover rejection validation
- [x] Fast API and repository tests cover the new behavior
- [x] PostgreSQL integration testing covers rejection persistence
- [x] Existing backend fast tests pass
- [x] PostgreSQL integration tests pass
- [x] Frontend lint passes
- [x] Frontend production build passes
- [x] Existing container validation remains successful
- [x] Deployment to the Raspberry Pi succeeds
- [x] Existing production application data remains intact after deployment
- [x] Final rejection-tracking behavior is documented

### Phase 9A Result

Phase 9A added validated rejection tracking across the backend models, repositories, API, and frontend create/edit/display workflows. An additive Alembic migration introduced a nullable column and PostgreSQL constraints while preserving existing production data. Existing records received no inferred or backfilled rejection reasons.

## Phase 9B: Application Analytics API - **Completed**

### Goal

Provide a read-only summary of currently stored applications without inferring historical status transitions or conversion-funnel metrics.

### Completed Deliverables

- `GET /analytics/applications`
- `total_applications` and `current_status_counts`
- `rejection_reason_counts` for currently rejected applications
- `rejected_without_recorded_reason`, keeping null reasons separate from explicit `no_reason_provided`
- `applications_by_month`, grouped by the year and month of `application_date`
- Current-record semantics: edits and deletions can change subsequent summaries, including counts for earlier months

The detailed response contract and aggregation behavior are documented in [Application Analytics](architecture.md#application-analytics).

### Definition of Done

- [x] The endpoint summarizes the current stored dataset, including an empty dataset
- [x] Current status counts, rejection counts, and monthly application counts are returned
- [x] Missing rejection reasons remain distinct from explicit `no_reason_provided`
- [x] Analytics behavior is covered by automated tests
- [x] No status history or funnel metrics are inferred

### Phase 9B Result

The application exposes analytics through the existing repository abstraction without adding stored analytics data or changing the database schema.

## Phase 9C: Analytics Dashboard - **Completed**

### Goal

Make application analytics readable in the frontend while retaining the API's current-record semantics.

### Completed Deliverables

- Total application summary and current status distribution
- Rejection reason distribution and separate visibility of rejected applications without a recorded reason
- Applications submitted by month, based on `application_date`
- CSS-only charts with readable labels/counts and accessible text; decorative bars are hidden from assistive technology
- Independent analytics request state with loading, empty, error, and retry behavior
- Refresh after successful create, update, and delete operations
- Dashboard covering all stored applications independently of the application-list status filter
- No chart dependency

### Definition of Done

- [x] Totals, distributions, missing rejection reasons, and monthly counts are displayed
- [x] Values remain readable without relying on visual bar lengths
- [x] Analytics loading and errors are handled independently of the application list, with retry support
- [x] Successful CRUD mutations refresh analytics
- [x] Application-list filtering does not change the dashboard's dataset
- [x] Charts use CSS without an added chart library

### Phase 9C Result

The frontend provides an accessible summary of all currently stored applications, including feedback when a refresh fails and displayed figures may be stale.

## Phase 9D: German Frontend Localization - **Completed**

### Goal

Provide German-only frontend presentation while keeping backend, domain, and API values language-neutral.

### Completed Deliverables

- German visible frontend UI and application-provided messages
- German status and rejection-reason display labels
- German date and month formatting
- German document language, title, and description metadata
- Unchanged backend/domain/API values, with translation confined to presentation
- No localization dependency, language selector, language-preference persistence, or language detection

### Definition of Done

- [x] Frontend text and display labels are German
- [x] Dates and months use German formatting
- [x] Document language and metadata match the German interface
- [x] Stored values and API contracts remain unchanged
- [x] Localization requires no added dependency or language-selection mechanism

### Phase 9D Result

The tracker presents a German interface while preserving existing domain behavior and API compatibility. Phases 9A–9D are complete.

## Phase 10: AI Job Description Analyzer - **Deferred / Optional**

### Goal

Retain AI-assisted job-description analysis as a possible future feature.

### Reason for Deferral

The tracker is currently used mainly for initiative applications, which often have no job description to analyze. Building the feature now would add complexity without enough day-to-day value.

### Revisit Condition

Reconsider this feature when analyzing real job descriptions becomes a recurring need.

## Phase 11: Mobile-First Application Tracker UX - **Completed**

### Goal

Make the tracker comfortable for frequent iPhone use, including use from the home screen, while preserving desktop usability, German UI, accessibility, existing domain behavior, and analytics semantics.

### Implemented Deliverables

- Mobile-first layout with clearer visual hierarchy and touch-friendly controls
- Dark-only UI with no light mode or theme toggle
- Easier-to-scan application cards with independently expandable details
- Search by company and position, composed with the existing status filter
- Sorting by application date or company, with newest application date as the default
- Collapsed cards showing company, optional position, current status, and application date
- Expanded cards exposing complete details and actions
- Useful no-results feedback and reset behavior
- Improved mobile create/edit UX, including form placement, field grouping, validation feedback, and save/cancel interaction
- Inline mobile create/edit workflow retained and improved without introducing a dialog/modal
- Usable forms and actions with the iPhone keyboard open
- Custom application icon, browser favicon, and Apple touch icon
- Web app manifest and Apple Home Screen metadata for standalone-style launching
- Manual validation in iPhone Safari, installed home-screen mode, and a desktop browser
- iOS/WebKit date-input overflow fixed and verified on a real iPhone

### Non-Goals

- Light mode or theme switching
- Language selector
- AI job-description analyzer
- New analytics metrics or status history
- Changes to rejection semantics
- Backend/API redesign or database changes
- Infrastructure, deployment, network, or monitoring changes
- Native iOS application
- Offline synchronization, service-worker caching, or push notifications
- New UI, state-management, chart, or i18n dependencies unless later inspection demonstrates a real need

### Definition of Done

- [x] The interface remains dark independently of the device theme
- [x] Important application information is scannable from collapsed cards
- [x] Full application details and actions remain accessible
- [x] Search, status filtering, and sorting compose correctly, including no-results/reset behavior and after CRUD mutations
- [x] German UI and German date/month formatting are preserved
- [x] Analytics retain their current-record semantics, cover all stored applications independently of list controls, and refresh after successful CRUD mutations
- [x] The favicon and home-screen icons display correctly, with appropriate manifest metadata and icon assets
- [x] Desktop usability and existing domain behavior are preserved
- [x] Frontend lint, production build, and relevant interaction validation pass
- [x] Labels, contrast, touch targets, focus visibility, keyboard navigation, and expansion controls remain usable
- [x] Normal iPhone widths require no horizontal scrolling
- [x] Create, edit, and delete workflows remain comfortable on an iPhone
- [x] Forms and their actions remain usable with the iPhone keyboard open
- [x] The intended installed iPhone experience is verified over the existing private HTTPS access
- [x] Documentation reflects the final UX and installation assets
