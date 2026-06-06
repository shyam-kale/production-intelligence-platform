# Production Deployment Checklist

Complete checklist for deploying the Production Intelligence Platform to production.

## Pre-Deployment

### Security

- [ ] Change default admin password
- [ ] Generate secure JWT secret (32+ characters)
  ```bash
  openssl rand -base64 32
  ```
- [ ] Set strong database password
- [ ] Review and update all `.env` values
- [ ] Remove or secure actuator endpoints
- [ ] Enable HTTPS/TLS
- [ ] Configure firewall rules
- [ ] Set up VPN or bastion host for database access
- [ ] Review IAM roles and permissions (AWS)
- [ ] Enable AWS CloudTrail (audit logging)
- [ ] Configure security groups (AWS)

### Configuration

- [ ] Set `LOG_LEVEL=INFO` or `WARN` (not DEBUG)
- [ ] Configure proper database connection pool size
- [ ] Set appropriate incident detection thresholds
- [ ] Configure rate limiting for production load
- [ ] Set up proper CORS origins
- [ ] Configure session timeout
- [ ] Set up proper timezone (UTC recommended)
- [ ] Configure backup retention policies

### Infrastructure

- [ ] Provision VPC with public and private subnets
- [ ] Set up RDS MySQL with Multi-AZ
- [ ] Create S3 bucket with encryption
- [ ] Configure CloudWatch log groups
- [ ] Set up IAM roles (no hardcoded credentials)
- [ ] Configure auto-scaling groups
- [ ] Set up load balancer
- [ ] Configure DNS records
- [ ] Set up SSL/TLS certificates

### Monitoring

- [ ] Configure CloudWatch alarms
- [ ] Set up log aggregation
- [ ] Configure application metrics
- [ ] Set up uptime monitoring
- [ ] Configure alerting (email, Slack, PagerDuty)
- [ ] Set up dashboard for key metrics
- [ ] Configure error tracking (Sentry, etc.)

### Backup & Recovery

- [ ] Configure automated database backups
- [ ] Test database restore procedure
- [ ] Set up S3 bucket versioning
- [ ] Configure backup retention policy
- [ ] Document disaster recovery procedure
- [ ] Test failover scenarios

## Deployment Steps

### 1. Infrastructure (Terraform)

```bash
cd terraform

# Initialize
terraform init

# Review plan
terraform plan \
  -var="db_password=<SECURE_PASSWORD>" \
  -out=tfplan

# Apply
terraform apply tfplan

# Save outputs
terraform output > ../terraform-outputs.txt
```

### 2. Database Setup

```bash
# Get RDS endpoint from Terraform output
RDS_ENDPOINT=$(terraform output -raw rds_endpoint)

# Connect and verify
mysql -h $RDS_ENDPOINT -u pip_admin -p pip_db

# Flyway will run migrations automatically on first backend start
```

### 3. Build and Push Docker Images

```bash
# Set variables
AWS_ACCOUNT_ID=<your-account-id>
AWS_REGION=us-east-1
ECR_REGISTRY=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Login to ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $ECR_REGISTRY

# Create repositories
aws ecr create-repository --repository-name pip-backend --region $AWS_REGION
aws ecr create-repository --repository-name pip-frontend --region $AWS_REGION

# Build and push backend
docker build -t pip-backend:latest -f docker/backend/Dockerfile backend/
docker tag pip-backend:latest $ECR_REGISTRY/pip-backend:latest
docker push $ECR_REGISTRY/pip-backend:latest

# Build and push frontend
docker build -t pip-frontend:latest -f docker/frontend/Dockerfile frontend/
docker tag pip-frontend:latest $ECR_REGISTRY/pip-frontend:latest
docker push $ECR_REGISTRY/pip-frontend:latest
```

### 4. Kubernetes Secrets

```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Create database secret
kubectl create secret generic pip-db-secret \
  --from-literal=host=<RDS_ENDPOINT> \
  --from-literal=username=pip_admin \
  --from-literal=password=<DB_PASSWORD> \
  -n production-intelligence

# Create JWT secret
kubectl create secret generic pip-jwt-secret \
  --from-literal=secret=<JWT_SECRET> \
  -n production-intelligence

# Verify secrets
kubectl get secrets -n production-intelligence
```

### 5. Update Kubernetes Manifests

```bash
# Update image references in k8s/*.yaml
# Replace <AWS_ACCOUNT_ID> and <REGION> with actual values

sed -i "s/<AWS_ACCOUNT_ID>/$AWS_ACCOUNT_ID/g" k8s/*.yaml
sed -i "s/<REGION>/$AWS_REGION/g" k8s/*.yaml

# Update IAM role ARN in backend-deployment.yaml
BACKEND_ROLE_ARN=$(cd terraform && terraform output -raw backend_role_arn)
sed -i "s|arn:aws:iam::<AWS_ACCOUNT_ID>:role/PIPBackendRole|$BACKEND_ROLE_ARN|g" k8s/backend-deployment.yaml
```

### 6. Deploy to Kubernetes

```bash
# Apply manifests
kubectl apply -f k8s/

# Watch deployment
kubectl get pods -n production-intelligence -w

# Check logs
kubectl logs -f deployment/pip-backend -n production-intelligence
kubectl logs -f deployment/pip-frontend -n production-intelligence
```

### 7. Set Up Argo CD (GitOps)

```bash
# Install Argo CD
kubectl create namespace argocd
kubectl apply -n argocd -f \
  https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d

# Port forward to access UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Login at https://localhost:8080
# Username: admin
# Password: <from above>

# Update argocd/application.yaml with your Git repo URL
# Apply application
kubectl apply -f argocd/application.yaml

# Argo CD will now auto-sync from Git
```

### 8. Configure DNS and Load Balancer

```bash
# Get load balancer URL
kubectl get ingress pip-ingress -n production-intelligence

# Create DNS record pointing to load balancer
# Example: pip.yourdomain.com -> <LOAD_BALANCER_URL>
```

### 9. SSL/TLS Certificate

```bash
# Option 1: AWS Certificate Manager
aws acm request-certificate \
  --domain-name pip.yourdomain.com \
  --validation-method DNS

# Option 2: Let's Encrypt with cert-manager
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml

# Create ClusterIssuer for Let's Encrypt
# (See k8s/cert-manager-issuer.yaml example)
```

## Post-Deployment

### Verification

- [ ] Access frontend at https://pip.yourdomain.com
- [ ] Login with admin credentials
- [ ] Verify dashboard loads
- [ ] Check incident detection is running
- [ ] Test deployment safety analyzer
- [ ] Verify CloudWatch integration
- [ ] Test S3 report generation
- [ ] Check all API endpoints
- [ ] Verify database connectivity
- [ ] Test authentication and authorization

### Monitoring Setup

```bash
# Check CloudWatch logs
aws logs tail /production-intelligence/app --follow

# Check metrics
aws cloudwatch get-metric-statistics \
  --namespace ProductionIntelligence \
  --metric-name CPUUtilization \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average

# Set up alarms
aws cloudwatch put-metric-alarm \
  --alarm-name pip-backend-high-cpu \
  --alarm-description "Backend CPU > 80%" \
  --metric-name CPUUtilization \
  --namespace AWS/ECS \
  --statistic Average \
  --period 300 \
  --threshold 80 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 2
```

### Performance Tuning

- [ ] Monitor response times
- [ ] Check database query performance
- [ ] Review connection pool usage
- [ ] Monitor memory usage
- [ ] Check cache hit rates
- [ ] Review log volume
- [ ] Optimize slow queries
- [ ] Adjust auto-scaling thresholds

### Documentation

- [ ] Document deployment architecture
- [ ] Create runbook for common operations
- [ ] Document rollback procedure
- [ ] Create incident response plan
- [ ] Document backup/restore procedure
- [ ] Update team wiki/docs
- [ ] Share access credentials securely

## Rollback Procedure

### Using Argo CD (GitOps)

```bash
# Rollback to previous version via Git
git revert <commit-hash>
git push

# Or use Argo CD UI/CLI
argocd app rollback production-intelligence-platform <revision>
```

### Manual Rollback

```bash
# Rollback deployment
kubectl rollout undo deployment/pip-backend -n production-intelligence
kubectl rollout undo deployment/pip-frontend -n production-intelligence

# Check status
kubectl rollout status deployment/pip-backend -n production-intelligence
```

### Database Rollback

```bash
# Restore from RDS snapshot
aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier pip-db-restored \
  --db-snapshot-identifier <snapshot-id>

# Update connection string in secrets
kubectl edit secret pip-db-secret -n production-intelligence
```

## Maintenance

### Regular Tasks

**Daily:**
- [ ] Check application logs for errors
- [ ] Review CloudWatch alarms
- [ ] Monitor resource usage

**Weekly:**
- [ ] Review incident trends
- [ ] Check database performance
- [ ] Review security logs
- [ ] Update dependencies (if needed)

**Monthly:**
- [ ] Review and rotate credentials
- [ ] Test backup restore
- [ ] Review and optimize costs
- [ ] Update documentation
- [ ] Security audit

### Updates

```bash
# Update backend
docker build -t pip-backend:v1.1.0 -f docker/backend/Dockerfile backend/
docker tag pip-backend:v1.1.0 $ECR_REGISTRY/pip-backend:v1.1.0
docker push $ECR_REGISTRY/pip-backend:v1.1.0

# Update Kubernetes
kubectl set image deployment/pip-backend \
  backend=$ECR_REGISTRY/pip-backend:v1.1.0 \
  -n production-intelligence

# Or update via Git (if using Argo CD)
# Update image tag in k8s/backend-deployment.yaml
# Commit and push - Argo CD will auto-sync
```

## Troubleshooting Production

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues.

### Quick Diagnostics

```bash
# Check pod status
kubectl get pods -n production-intelligence

# Check logs
kubectl logs -f deployment/pip-backend -n production-intelligence --tail=100

# Check events
kubectl get events -n production-intelligence --sort-by='.lastTimestamp'

# Check resource usage
kubectl top pods -n production-intelligence

# Describe pod for details
kubectl describe pod <pod-name> -n production-intelligence

# Execute command in pod
kubectl exec -it <pod-name> -n production-intelligence -- /bin/sh
```

## Security Incident Response

1. **Isolate**: Scale down affected pods or block traffic
2. **Investigate**: Check logs, metrics, and audit trails
3. **Contain**: Apply security patches or configuration changes
4. **Recover**: Restore from known good state
5. **Review**: Post-mortem and update procedures

## Support Contacts

- **Infrastructure**: [team@example.com]
- **Application**: [dev@example.com]
- **Security**: [security@example.com]
- **On-call**: [PagerDuty/Slack channel]
