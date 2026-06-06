# Troubleshooting Guide

Common issues and solutions for the Production Intelligence Platform.

## Table of Contents
- [Installation Issues](#installation-issues)
- [Docker Issues](#docker-issues)
- [Database Issues](#database-issues)
- [Backend Issues](#backend-issues)
- [Frontend Issues](#frontend-issues)
- [AWS Integration Issues](#aws-integration-issues)
- [Performance Issues](#performance-issues)

---

## Installation Issues

### Setup Script Won't Run (Linux/macOS)

**Problem**: `Permission denied` when running `./setup.sh`

**Solution**:
```bash
chmod +x setup.sh
./setup.sh
```

### Setup Script Won't Run (Windows)

**Problem**: PowerShell execution policy prevents script

**Solution**:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup.ps1
```

### Missing Dependencies

**Problem**: Docker or Docker Compose not found

**Solution**:
- **Windows/macOS**: Install [Docker Desktop](https://www.docker.com/products/docker-desktop)
- **Linux**: Follow [official Docker installation](https://docs.docker.com/engine/install/)

---

## Docker Issues

### Port Already in Use

**Problem**: `Error: bind: address already in use`

**Solution 1** - Stop conflicting service:
```bash
# Find what's using the port
# Linux/macOS
sudo lsof -i :80
sudo lsof -i :8080

# Windows
netstat -ano | findstr :80
netstat -ano | findstr :8080

# Kill the process or stop the service
```

**Solution 2** - Change ports in `docker-compose.yml`:
```yaml
services:
  frontend:
    ports:
      - "8081:80"  # Changed from 80
  backend:
    ports:
      - "8082:8080"  # Changed from 8080
```

### Docker Permission Denied (Linux)

**Problem**: `permission denied while trying to connect to the Docker daemon`

**Solution**:
```bash
# Add user to docker group
sudo usermod -aG docker $USER

# Apply changes
newgrp docker

# Or logout and login again
```

### Containers Keep Restarting

**Problem**: Services restart continuously

**Solution**:
```bash
# Check logs
docker-compose logs backend
docker-compose logs mysql

# Common causes:
# 1. MySQL not ready → wait 30-60 seconds
# 2. Invalid configuration → check .env file
# 3. Port conflicts → see "Port Already in Use"
```

### Out of Disk Space

**Problem**: `no space left on device`

**Solution**:
```bash
# Clean up Docker
docker system prune -a --volumes

# Remove old images
docker image prune -a

# Check disk usage
docker system df
```

---

## Database Issues

### MySQL Won't Start

**Problem**: MySQL container exits immediately

**Solution 1** - Check logs:
```bash
docker-compose logs mysql
```

**Solution 2** - Remove corrupted volume:
```bash
docker-compose down -v
docker-compose up -d
```

**Solution 3** - Check password in `.env`:
```bash
# Ensure DB_PASSWORD is set and doesn't contain special characters that need escaping
DB_PASSWORD=SimplePassword123
```

### Connection Refused

**Problem**: `Connection refused` or `Can't connect to MySQL server`

**Solution**:
```bash
# Wait for MySQL to be ready (first start takes 30-60 seconds)
docker-compose logs -f mysql

# Look for: "ready for connections"

# Check MySQL is healthy
docker-compose ps
# Should show "healthy" status
```

### Database Migration Fails

**Problem**: Flyway migration errors

**Solution**:
```bash
# Check backend logs
docker-compose logs backend | grep -i flyway

# Reset database (WARNING: deletes all data)
docker-compose down -v
docker-compose up -d
```

### Can't Connect to MySQL Shell

**Problem**: `Access denied` when running `make db-shell`

**Solution**:
```bash
# Use correct credentials from .env
docker-compose exec mysql mysql -u pip_user -p
# Enter password from .env DB_PASSWORD

# Or as root
docker-compose exec mysql mysql -u root -p
# Enter password from .env DB_PASSWORD
```

---

## Backend Issues

### Backend Won't Start

**Problem**: Backend container exits or restarts

**Solution 1** - Check logs:
```bash
docker-compose logs backend
```

**Solution 2** - Common issues:

**Invalid JWT_SECRET**:
```bash
# In .env, ensure JWT_SECRET is at least 32 characters
JWT_SECRET=your-secure-256-bit-secret-key-must-be-at-least-32-characters-long
```

**MySQL not ready**:
```bash
# Wait for MySQL to be healthy
docker-compose ps mysql
# Should show "healthy"
```

**Port conflict**:
```bash
# Change SERVER_PORT in .env
SERVER_PORT=8082
```

### 401 Unauthorized Errors

**Problem**: All API calls return 401

**Solution**:
```bash
# 1. Check JWT_SECRET is consistent
# 2. Login again to get fresh token
# 3. Check token expiration (default 15 min)
# 4. Clear browser localStorage and login again
```

### 500 Internal Server Error

**Problem**: API returns 500 errors

**Solution**:
```bash
# Check backend logs for stack trace
docker-compose logs backend | tail -100

# Common causes:
# 1. Database connection lost
# 2. AWS credentials invalid (if using CloudWatch/S3)
# 3. Configuration error in .env
```

### Incident Detection Not Working

**Problem**: No incidents being created

**Solution**:
```bash
# 1. Check detection engine is running
docker-compose logs backend | grep "Detection cycle"

# 2. Verify CloudWatch credentials (if using AWS)
# In .env:
AWS_ACCESS_KEY_ID=your-key
AWS_SECRET_ACCESS_KEY=your-secret
AWS_REGION=us-east-1

# 3. Check thresholds aren't too high
# Lower thresholds in .env for testing:
INCIDENT_ERROR_RATE=1.0
INCIDENT_CPU=50.0
```

### High Memory Usage

**Problem**: Backend using too much memory

**Solution**:
```bash
# Adjust JVM memory in docker-compose.yml
services:
  backend:
    environment:
      JAVA_OPTS: "-Xmx512m -Xms256m"
```

---

## Frontend Issues

### Frontend Shows Blank Page

**Problem**: White screen or blank page

**Solution 1** - Check browser console (F12):
```
Look for JavaScript errors or failed API calls
```

**Solution 2** - Check nginx logs:
```bash
docker-compose logs frontend
```

**Solution 3** - Rebuild frontend:
```bash
docker-compose build --no-cache frontend
docker-compose up -d frontend
```

### API Calls Fail (CORS)

**Problem**: CORS errors in browser console

**Solution**:
```bash
# Check nginx.conf proxy configuration
# Ensure backend URL is correct in frontend/docker/nginx.conf

location /api/ {
    proxy_pass http://backend:8080;
    # ... other proxy settings
}
```

### Login Doesn't Work

**Problem**: Login button does nothing or shows error

**Solution 1** - Check default credentials:
```
Username: admin
Password: Admin@123
```

**Solution 2** - Check backend is accessible:
```bash
curl http://localhost:8080/actuator/health
# Should return: {"status":"UP"}
```

**Solution 3** - Clear browser cache and localStorage:
```javascript
// In browser console (F12)
localStorage.clear();
location.reload();
```

---

## AWS Integration Issues

### CloudWatch Metrics Not Loading

**Problem**: Deployment safety shows "CloudWatch unavailable"

**Solution**:
```bash
# 1. Set AWS credentials in .env
AWS_ACCESS_KEY_ID=your-key
AWS_SECRET_ACCESS_KEY=your-secret
AWS_REGION=us-east-1

# 2. Verify IAM permissions
# User needs: cloudwatch:GetMetricData, cloudwatch:GetMetricStatistics

# 3. Check CloudWatch log group exists
CW_LOG_GROUP=/production-intelligence/app

# 4. Restart backend
docker-compose restart backend
```

### S3 Upload Fails

**Problem**: Report generation fails with S3 error

**Solution**:
```bash
# 1. Check S3 bucket exists
aws s3 ls s3://production-intelligence-reports

# 2. Verify IAM permissions
# User needs: s3:PutObject, s3:GetObject, s3:ListBucket

# 3. Check bucket name in .env
S3_BUCKET=production-intelligence-reports

# 4. Verify region matches
AWS_REGION=us-east-1
```

### Circuit Breaker Open

**Problem**: "CloudWatch circuit open" in logs

**Solution**:
```bash
# Circuit breaker opens after repeated failures
# 1. Fix underlying AWS connectivity issue
# 2. Wait 30 seconds for circuit to half-open
# 3. Successful calls will close circuit

# Check backend logs
docker-compose logs backend | grep -i circuit
```

---

## Performance Issues

### Slow API Responses

**Problem**: API calls take too long

**Solution**:
```bash
# 1. Check database performance
docker stats pip-mysql

# 2. Add database indexes (already included in migrations)

# 3. Increase connection pool
# In application.yml:
spring:
  datasource:
    hikari:
      maximum-pool-size: 30  # Increase from 20
```

### High CPU Usage

**Problem**: Container using 100% CPU

**Solution**:
```bash
# Check which container
docker stats

# Backend high CPU:
# 1. Check for infinite loops in logs
# 2. Reduce detection frequency
#    Change INCIDENT_DETECTION_INTERVAL_MS in application.yml

# MySQL high CPU:
# 1. Check slow queries
# 2. Ensure indexes are created
# 3. Increase MySQL memory
```

### Database Growing Too Large

**Problem**: MySQL volume using too much disk

**Solution**:
```bash
# 1. Clean old metrics (add to application)
# 2. Archive old incidents
# 3. Purge old reports from S3

# Check volume size
docker system df -v

# Backup and recreate
docker-compose exec mysql mysqldump -u root -p pip_db > backup.sql
docker-compose down -v
docker-compose up -d
# Restore if needed
```

---

## Getting More Help

### Enable Debug Logging

```bash
# In .env
LOG_LEVEL=DEBUG

# Restart
docker-compose restart backend
```

### Collect Diagnostic Information

```bash
# System info
docker version
docker-compose version

# Container status
docker-compose ps

# Logs
docker-compose logs > logs.txt

# Resource usage
docker stats --no-stream

# Network
docker network inspect production-intelligence-platform_pip-network
```

### Report an Issue

When reporting issues, include:
1. Operating system and version
2. Docker and Docker Compose versions
3. Output of `docker-compose ps`
4. Relevant logs from `docker-compose logs`
5. Contents of `.env` (remove sensitive values)
6. Steps to reproduce

---

## Quick Fixes Checklist

- [ ] Waited 60 seconds after `docker-compose up`
- [ ] Checked `docker-compose ps` - all services "healthy"
- [ ] Verified `.env` file exists and JWT_SECRET is 32+ chars
- [ ] Checked `docker-compose logs` for errors
- [ ] Tried `docker-compose restart`
- [ ] Tried `docker-compose down && docker-compose up -d`
- [ ] Checked ports 80 and 8080 aren't in use
- [ ] Verified Docker has enough resources (4GB+ RAM)
- [ ] Cleared browser cache and localStorage
- [ ] Tried different browser or incognito mode
