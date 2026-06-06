# Quick Start Guide

Get the Production Intelligence Platform running in under 5 minutes.

## Prerequisites

- **Docker** and **Docker Compose** (required)
- **Java 17+** and **Maven** (optional, for development)
- **Node.js 18+** (optional, for frontend development)

## Installation

### Option 1: Automated Setup (Recommended)

#### Linux / macOS
```bash
chmod +x setup.sh
./setup.sh
```

#### Windows (PowerShell)
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup.ps1
```

### Option 2: Manual Setup

1. **Copy environment file**
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` and set a secure JWT secret** (at least 32 characters)
   ```bash
   # Generate a random secret (Linux/macOS)
   openssl rand -base64 32
   
   # Or use any secure random string
   JWT_SECRET=your-secure-256-bit-secret-key-here
   ```

3. **Start the application**
   ```bash
   docker-compose up -d
   ```

4. **Wait for services to start** (~30 seconds)
   ```bash
   docker-compose logs -f
   ```

## Access the Application

- **Frontend**: http://localhost
- **Backend API**: http://localhost:8080
- **Health Check**: http://localhost:8080/actuator/health

### Default Credentials
- **Username**: `admin`
- **Password**: `Admin@123`

⚠️ **Change the default password immediately in production!**

## Using Makefile (Alternative)

If you have `make` installed:

```bash
# Setup
make setup

# Start
make start

# View logs
make logs

# Stop
make stop

# Clean everything
make clean
```

## Troubleshooting

### Port Already in Use

If port 80 or 8080 is already in use, edit `docker-compose.yml`:

```yaml
services:
  frontend:
    ports:
      - "8081:80"  # Change 80 to 8081
  
  backend:
    ports:
      - "8082:8080"  # Change 8080 to 8082
```

### MySQL Connection Issues

Wait for MySQL to fully initialize (first startup takes ~30 seconds):

```bash
docker-compose logs mysql
```

Look for: `ready for connections`

### Backend Won't Start

Check backend logs:
```bash
docker-compose logs backend
```

Common issues:
- MySQL not ready → wait longer
- Invalid JWT_SECRET → check `.env` file (must be 32+ chars)
- Port conflict → change `SERVER_PORT` in `.env`

### Docker Permission Denied (Linux)

Add your user to the docker group:
```bash
sudo usermod -aG docker $USER
newgrp docker
```

## Development Mode

### Backend Development
```bash
# Start MySQL only
docker-compose up -d mysql

# Run backend locally
cd backend
mvn spring-boot:run
```

### Frontend Development
```bash
# Start backend
docker-compose up -d backend

# Run frontend locally
cd frontend
npm install
npm run dev
```

Frontend will be available at http://localhost:3000

## Next Steps

1. **Change default password** - Login and update admin password
2. **Configure AWS** - Set AWS credentials in `.env` for CloudWatch/S3 integration
3. **Customize thresholds** - Adjust incident detection thresholds in `.env`
4. **Review logs** - Check `docker-compose logs` for any warnings

## Useful Commands

```bash
# View all logs
docker-compose logs -f

# View backend logs only
docker-compose logs -f backend

# Restart services
docker-compose restart

# Stop and remove everything
docker-compose down -v

# Rebuild images
docker-compose build --no-cache

# Connect to MySQL
docker-compose exec mysql mysql -u pip_user -p pip_db

# Run tests
cd backend && mvn test
```

## Getting Help

- Check the main [README.md](README.md) for detailed documentation
- Review [docker-compose.yml](docker-compose.yml) for service configuration
- Check `.env` file for configuration options

## Production Deployment

For production deployment to AWS/Kubernetes, see:
- [README.md - AWS Deployment](README.md#aws-deployment)
- [terraform/](terraform/) - Infrastructure as Code
- [k8s/](k8s/) - Kubernetes manifests
- [argocd/](argocd/) - GitOps configuration
