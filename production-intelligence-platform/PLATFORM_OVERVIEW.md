# Production Intelligence Platform - Complete Overview

## What is This Platform?

The Production Intelligence Platform is an enterprise-grade system that monitors your production environment, detects incidents automatically, evaluates deployment safety, and generates comprehensive reports.

## Key Capabilities

### 1. Incident Detection Engine
- **Automatic monitoring** of CloudWatch metrics every 2 minutes
- **Anomaly detection** for error rates, latency, CPU, and memory
- **Smart deduplication** prevents duplicate incidents
- **Severity classification**: LOW, MEDIUM, HIGH, CRITICAL
- **Alert generation** with threshold tracking

### 2. Deployment Safety Analyzer
- **Real-time health assessment** before deployments
- **Risk scoring** based on multiple metrics
- **Three-tier decision**: SAFE / RISKY / BLOCKED
- **Prevents bad deployments** automatically

### 3. Log Analysis
- **Structured log parsing** (JSON format)
- **Correlation ID tracing** for request tracking
- **Root cause identification** from error patterns
- **Error frequency analysis** and pattern detection

### 4. Report Generation
- **Automated report creation** for incidents and metrics
- **S3 storage** with encryption
- **Scheduled and on-demand** generation
- **Multiple report types**: Incident Summary, Deployment Safety, Metrics Overview

### 5. Dashboard & UI
- **Real-time metrics** display
- **Incident management** (acknowledge, resolve)
- **Deployment safety checks** with visual indicators
- **User authentication** with JWT tokens

## Architecture Highlights

### Clean Architecture
- **Domain Layer**: Pure business logic (entities, repositories)
- **Application Layer**: Use cases and services
- **Infrastructure Layer**: External integrations (AWS, database, security)
- **API Layer**: REST controllers with versioning

### Security First
- ✅ **No hardcoded credentials** - uses IAM roles
- ✅ **JWT authentication** with refresh tokens
- ✅ **BCrypt password hashing** (strength 12)
- ✅ **Rate limiting** per IP (100 req/min)
- ✅ **Circuit breaker** on all AWS calls
- ✅ **SQL injection prevention** via JPA
- ✅ **XSS prevention** via security headers
- ✅ **Encrypted storage** (S3 AES-256, RDS encryption)

### Resilience Patterns
- **Circuit Breaker**: Prevents cascading failures
- **Retry Logic**: Exponential backoff on transient errors
- **Health Checks**: Liveness and readiness probes
- **Graceful Degradation**: Fallback responses when AWS unavailable

### Production Ready
- **Multi-AZ RDS**: High availability database
- **Auto-scaling**: Kubernetes HPA support
- **Rolling updates**: Zero-downtime deployments
- **GitOps**: Argo CD for version-controlled deployments
- **Monitoring**: CloudWatch integration
- **Logging**: Structured logs with correlation IDs

## Technology Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| Backend Language | Java | 17 |
| Backend Framework | Spring Boot | 3.1.5 |
| Frontend Framework | React | 18 |
| Frontend Build | Vite | 5.0 |
| Database | MySQL | 8.0 |
| Cloud Provider | AWS | - |
| Container Runtime | Docker | - |
| Orchestration | Kubernetes | - |
| IaC | Terraform | 1.5+ |
| GitOps | Argo CD | - |
| Authentication | JWT | - |
| Circuit Breaker | Resilience4j | 2.1.0 |
| Rate Limiting | Bucket4j | 7.6.0 |
| Database Migration | Flyway | - |
| Caching | Caffeine | - |

## File Structure

```
production-intelligence-platform/
├── 📄 README.md                    # Main documentation
├── 📄 QUICKSTART.md                # 5-minute setup guide
├── 📄 TROUBLESHOOTING.md           # Common issues & solutions
├── 📄 DEPLOYMENT.md                # Production deployment checklist
├── 📄 CONTRIBUTING.md              # Development guidelines
├── 📄 PLATFORM_OVERVIEW.md         # This file
│
├── 🔧 setup.sh / setup.ps1         # Automated setup (Linux/Mac/Windows)
├── 🔧 health-check.sh              # Health verification script
├── 🔧 Makefile                     # Common commands
├── 🔧 docker-compose.yml           # Local development environment
├── 🔧 .env.example                 # Environment template
├── 🔧 .gitignore                   # Git ignore rules
│
├── 📁 backend/                     # Java Spring Boot application
│   ├── src/main/java/com/platform/pip/
│   │   ├── ProductionIntelligenceApplication.java
│   │   ├── api/                    # REST controllers
│   │   │   ├── controller/         # AuthController, IncidentController, etc.
│   │   │   └── exception/          # Global exception handler
│   │   ├── application/service/    # Business logic
│   │   │   ├── IncidentDetectionEngine.java
│   │   │   ├── DeploymentSafetyAnalyzer.java
│   │   │   ├── LogAnalysisService.java
│   │   │   ├── AuthService.java
│   │   │   ├── IncidentService.java
│   │   │   └── ReportService.java
│   │   ├── domain/                 # Domain model
│   │   │   ├── model/              # JPA entities
│   │   │   └── repository/         # Spring Data repositories
│   │   └── infrastructure/         # External integrations
│   │       ├── aws/                # CloudWatch, S3 services
│   │       ├── security/           # JWT, Spring Security
│   │       └── ratelimit/          # Rate limiting filter
│   ├── src/main/resources/
│   │   ├── application.yml         # Main configuration
│   │   ├── application-test.yml    # Test configuration
│   │   └── db/migration/           # Flyway SQL migrations
│   ├── src/test/java/              # Unit and integration tests
│   └── pom.xml                     # Maven dependencies
│
├── 📁 frontend/                    # React TypeScript application
│   ├── src/
│   │   ├── pages/                  # Dashboard, Incidents, Deployment, Login
│   │   ├── components/             # Reusable UI components
│   │   ├── context/                # React context (Auth)
│   │   ├── api/                    # Axios client with interceptors
│   │   ├── App.tsx                 # Main app component
│   │   ├── main.tsx                # Entry point
│   │   └── index.css               # Tailwind CSS
│   ├── index.html                  # HTML template
│   ├── vite.config.ts              # Vite configuration
│   ├── tailwind.config.js          # Tailwind configuration
│   └── package.json                # NPM dependencies
│
├── 📁 terraform/                   # Infrastructure as Code
│   ├── main.tf                     # Root module
│   ├── variables.tf                # Input variables
│   └── modules/
│       ├── vpc/                    # VPC, subnets, NAT, security groups
│       ├── rds/                    # MySQL RDS (Multi-AZ)
│       ├── s3/                     # Reports bucket (encrypted)
│       └── iam/                    # IAM roles (IRSA for EKS)
│
├── 📁 k8s/                         # Kubernetes manifests
│   ├── namespace.yaml              # Namespace definition
│   ├── backend-deployment.yaml     # Backend deployment + service
│   └── frontend-deployment.yaml    # Frontend deployment + service + ingress
│
├── 📁 argocd/                      # GitOps configuration
│   └── application.yaml            # Argo CD application definition
│
├── 📁 docker/                      # Docker configurations
│   ├── backend/Dockerfile          # Multi-stage Java build
│   └── frontend/
│       ├── Dockerfile              # Multi-stage React + nginx
│       └── nginx.conf              # Nginx configuration
│
└── 📁 .github/workflows/           # CI/CD pipelines
    └── ci.yml                      # GitHub Actions workflow
```

## Quick Start Paths

### Path 1: Just Want to See It Running (5 minutes)
```bash
./setup.sh          # Automated setup
# Choose option 1: Start with Docker Compose
# Access: http://localhost
```

### Path 2: Local Development (15 minutes)
```bash
./setup.sh          # Automated setup
# Choose option 3: Setup development environment
cd backend && mvn spring-boot:run    # Terminal 1
cd frontend && npm run dev           # Terminal 2
```

### Path 3: Production Deployment (1-2 hours)
```bash
# 1. Provision infrastructure
cd terraform && terraform apply

# 2. Build and push images
docker build ... && docker push ...

# 3. Deploy to Kubernetes
kubectl apply -f k8s/

# 4. Setup GitOps
kubectl apply -f argocd/application.yaml
```

See [DEPLOYMENT.md](DEPLOYMENT.md) for complete production deployment guide.

## Common Use Cases

### Use Case 1: Monitor Production Services
1. Configure AWS credentials in `.env`
2. Set CloudWatch log group and metrics namespace
3. Start the platform
4. Detection engine automatically monitors every 2 minutes
5. View incidents in dashboard

### Use Case 2: Pre-Deployment Safety Check
1. Navigate to "Deployment Safety" page
2. Select service to analyze
3. Click "Analyze"
4. Get SAFE/RISKY/BLOCKED decision with metrics
5. Proceed or abort deployment based on result

### Use Case 3: Investigate Production Issue
1. Get correlationId from logs
2. Navigate to "Logs" → "Trace"
3. Enter correlationId
4. View complete request trace
5. Identify root cause from error patterns

### Use Case 4: Generate Incident Report
1. Navigate to "Reports"
2. Click "Generate Report"
3. Select date range
4. Report generated and uploaded to S3
5. Download or share report URL

## Configuration Options

All configuration via environment variables in `.env`:

### Critical Settings
- `JWT_SECRET`: Must be 32+ characters (security)
- `DB_PASSWORD`: Strong password for database
- `AWS_REGION`: AWS region for CloudWatch/S3

### Incident Detection Thresholds
- `INCIDENT_ERROR_RATE`: Error rate % threshold (default: 5.0)
- `INCIDENT_LATENCY_MS`: Latency threshold in ms (default: 2000)
- `INCIDENT_CPU`: CPU % threshold (default: 85.0)
- `INCIDENT_MEMORY`: Memory % threshold (default: 90.0)

### Deployment Safety Thresholds
- `DEPLOY_SAFE_ERROR`: Safe error rate % (default: 1.0)
- `DEPLOY_RISKY_ERROR`: Risky error rate % (default: 3.0)
- `DEPLOY_SAFE_CPU`: Safe CPU % (default: 60.0)
- `DEPLOY_RISKY_CPU`: Risky CPU % (default: 75.0)

See `.env.example` for all available options.

## Support & Resources

- **Quick Start**: [QUICKSTART.md](QUICKSTART.md)
- **Troubleshooting**: [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
- **Deployment**: [DEPLOYMENT.md](DEPLOYMENT.md)
- **Contributing**: [CONTRIBUTING.md](CONTRIBUTING.md)
- **Main Docs**: [README.md](README.md)

## License

This project is provided as-is for educational and production use.
