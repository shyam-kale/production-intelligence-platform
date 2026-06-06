# Production Intelligence Platform

A production-grade platform for analyzing logs and metrics to detect incidents, evaluate deployment risk, and generate reports.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        React 18 Frontend                        │
│              Dashboard · Incidents · Deployment Safety          │
└────────────────────────────┬────────────────────────────────────┘
                             │ REST /api/v1
┌────────────────────────────▼────────────────────────────────────┐
│                   Spring Boot 3.1.5 Backend                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │  Controllers │  │   Services   │  │  Detection Engine    │  │
│  │  /api/v1/*   │→ │  Auth/Incid  │→ │  (Scheduled, 2min)   │  │
│  └──────────────┘  └──────────────┘  └──────────────────────┘  │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              Domain Layer (DDD)                          │   │
│  │  User · Incident · MetricSnapshot · Alert · Report       │   │
│  └──────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              Infrastructure                              │   │
│  │  CloudWatchService · S3Service · JwtAuthFilter           │   │
│  │  RateLimitFilter · SecurityConfig                        │   │
│  └──────────────────────────────────────────────────────────┘   │
└──────────┬──────────────────────────────────┬───────────────────┘
           │                                  │
    ┌──────▼──────┐                   ┌───────▼──────┐
    │  MySQL 8    │                   │     AWS      │
    │  (RDS)      │                   │  CloudWatch  │
    │             │                   │  S3          │
    └─────────────┘                   └──────────────┘
```

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Backend | Java 17, Spring Boot 3.1.5 |
| Frontend | React 18, TypeScript, Vite, Tailwind CSS |
| Database | MySQL 8 (Amazon RDS) |
| Cloud | AWS (CloudWatch, S3, IAM) |
| Container | Docker (multi-stage builds) |
| Orchestration | Kubernetes |
| IaC | Terraform (modular) |
| GitOps | Argo CD |
| Auth | JWT (access + refresh tokens) |
| Resilience | Resilience4j (circuit breaker + retry) |
| Rate Limiting | Bucket4j |
| Migrations | Flyway |
| Caching | Caffeine |

## Project Structure

```
production-intelligence-platform/
├── setup.sh / setup.ps1         # Automated setup scripts
├── health-check.sh              # Health check script
├── Makefile                     # Common commands
├── docker-compose.yml           # Local development
├── .env.example                 # Environment template
├── QUICKSTART.md                # 5-minute setup guide
├── TROUBLESHOOTING.md           # Common issues & solutions
├── backend/
│   ├── src/main/java/com/platform/pip/
│   │   ├── ProductionIntelligenceApplication.java
│   │   ├── api/
│   │   │   ├── controller/          # REST controllers (/api/v1)
│   │   │   └── exception/           # Global exception handler
│   │   ├── application/service/     # Business logic
│   │   │   ├── AuthService.java
│   │   │   ├── IncidentDetectionEngine.java   # Core engine
│   │   │   ├── DeploymentSafetyAnalyzer.java  # SAFE/RISKY/BLOCKED
│   │   │   ├── LogAnalysisService.java
│   │   │   ├── IncidentService.java
│   │   │   └── ReportService.java
│   │   ├── domain/
│   │   │   ├── model/               # JPA entities (User, Incident, etc.)
│   │   │   └── repository/          # Spring Data repositories
│   │   └── infrastructure/
│   │       ├── aws/                 # CloudWatch + S3 services
│   │       ├── security/            # JWT, filters, Spring Security
│   │       └── ratelimit/           # Bucket4j rate limiter
│   └── src/main/resources/
│       ├── application.yml
│       └── db/migration/            # Flyway SQL migrations
├── frontend/
│   └── src/
│       ├── pages/                   # Dashboard, Incidents, Deployment, Login
│       ├── components/              # Layout
│       ├── context/                 # AuthContext
│       └── api/                     # Axios client with token refresh
├── terraform/
│   ├── main.tf                      # Root module
│   ├── variables.tf
│   └── modules/
│       ├── vpc/                     # VPC, subnets, NAT, security groups
│       ├── rds/                     # MySQL RDS (Multi-AZ)
│       ├── s3/                      # Reports bucket (encrypted)
│       └── iam/                     # IAM roles (IRSA for EKS)
├── k8s/
│   ├── namespace.yaml
│   ├── backend-deployment.yaml      # Deployment + Service + ServiceAccount
│   └── frontend-deployment.yaml     # Deployment + Service + Ingress
├── argocd/
│   └── application.yaml             # GitOps auto-sync config
├── docker/
│   ├── backend/Dockerfile           # Multi-stage Java build
│   └── frontend/Dockerfile          # Multi-stage React + nginx
└── docker-compose.yml               # Local development
```

## Quick Start (Local)

### Prerequisites
- Docker & Docker Compose (required)
- Java 17 + Maven (optional, for backend development)
- Node.js 18+ (optional, for frontend development)

### Automated Setup (Recommended)

**Linux / macOS:**
```bash
chmod +x setup.sh
./setup.sh
```

**Windows (PowerShell):**
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup.ps1
```

**Using Make:**
```bash
make setup
make start
```

### Manual Setup

1. **Copy environment file:**
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` and set secure values:**
   ```bash
   # Generate JWT secret (Linux/macOS)
   openssl rand -base64 32
   
   # Update .env with the generated secret
   JWT_SECRET=<your-generated-secret>
   DB_PASSWORD=<secure-password>
   ```

3. **Start services:**
   ```bash
   docker-compose up -d
   ```

4. **Check health:**
   ```bash
   chmod +x health-check.sh
   ./health-check.sh
   ```

### Access

- **Frontend**: http://localhost
- **Backend API**: http://localhost:8080
- **Health Check**: http://localhost:8080/actuator/health
- **Default login**: `admin` / `Admin@123` ⚠️ Change immediately!

### Troubleshooting

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues and solutions.

Quick fixes:
```bash
# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Clean restart
docker-compose down -v && docker-compose up -d

# Check health
./health-check.sh
```

## API Reference

### Authentication
```
POST /api/v1/auth/login      { username, password }  → { accessToken, refreshToken }
POST /api/v1/auth/refresh    { refreshToken }         → { accessToken, refreshToken }
POST /api/v1/auth/register   { username, email, password, fullName }
```

### Incidents
```
GET  /api/v1/incidents?status=OPEN&severity=HIGH&page=0&size=20
GET  /api/v1/incidents/{uuid}
POST /api/v1/incidents/{uuid}/acknowledge
POST /api/v1/incidents/{uuid}/resolve    { notes }
GET  /api/v1/incidents/stats
```

### Deployment Safety
```
GET  /api/v1/deployment/safety/{service}
     → { decision: SAFE|RISKY|BLOCKED, riskScore, reason, cpu, memory, errorRate, latencyMs }
```

### Logs
```
GET  /api/v1/logs/trace/{correlationId}
GET  /api/v1/logs/errors
```

### Reports
```
GET  /api/v1/reports
POST /api/v1/reports/generate?from=2024-01-01T00:00:00Z&to=2024-01-31T23:59:59Z
GET  /api/v1/reports/{id}
```

## AWS Deployment

### 1. Provision Infrastructure with Terraform

```bash
cd terraform

# Initialize
terraform init

# Plan
terraform plan -var="db_password=YourSecurePassword123!"

# Apply
terraform apply -var="db_password=YourSecurePassword123!"
```

### 2. Build and Push Docker Images

```bash
# Authenticate with ECR
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com

# Build and push backend
docker build -t pip-backend -f docker/backend/Dockerfile backend/
docker tag pip-backend:latest <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/pip-backend:latest
docker push <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/pip-backend:latest

# Build and push frontend
docker build -t pip-frontend -f docker/frontend/Dockerfile frontend/
docker tag pip-frontend:latest <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/pip-frontend:latest
docker push <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/pip-frontend:latest
```

### 3. Deploy to Kubernetes

```bash
# Update image references in k8s/*.yaml with your account ID and region

# Apply manifests
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/

# Create secrets
kubectl create secret generic pip-db-secret \
  --from-literal=host=<RDS_ENDPOINT> \
  --from-literal=username=pip_admin \
  --from-literal=password=<DB_PASSWORD> \
  -n production-intelligence

kubectl create secret generic pip-jwt-secret \
  --from-literal=secret=<YOUR_256_BIT_SECRET> \
  -n production-intelligence
```

### 4. Install Argo CD and Configure GitOps

```bash
# Install Argo CD
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Update argocd/application.yaml with your Git repo URL
# Apply the application
kubectl apply -f argocd/application.yaml

# Argo CD will auto-sync and deploy from Git
```

## Security

- **No hardcoded AWS credentials** — uses IAM roles (IRSA for EKS)
- **JWT authentication** with short-lived access tokens (15 min) and refresh tokens (7 days)
- **BCrypt password hashing** (strength 12)
- **Rate limiting** per IP (100 req/min default)
- **Circuit breaker** on all AWS calls (Resilience4j)
- **SQL injection prevention** via JPA parameterized queries
- **XSS prevention** via security headers in nginx
- **Encrypted S3** (AES-256 server-side encryption)
- **Encrypted RDS** (storage encryption enabled)
- **Private subnets** for RDS (no public access)

## Configuration Reference

Key environment variables:

| Variable | Description | Default |
|----------|-------------|---------|
| `DB_HOST` | MySQL host | localhost |
| `DB_PASSWORD` | MySQL password | — |
| `JWT_SECRET` | JWT signing key (≥32 chars) | — |
| `AWS_REGION` | AWS region | us-east-1 |
| `S3_BUCKET` | Reports S3 bucket | production-intelligence-reports |
| `CW_LOG_GROUP` | CloudWatch log group | /production-intelligence/app |
| `INCIDENT_ERROR_RATE` | Error rate threshold % | 5.0 |
| `INCIDENT_LATENCY_MS` | Latency threshold ms | 2000 |
| `INCIDENT_CPU` | CPU threshold % | 85.0 |
| `INCIDENT_MEMORY` | Memory threshold % | 90.0 |

## Running Tests

```bash
cd backend
./mvnw test
```
