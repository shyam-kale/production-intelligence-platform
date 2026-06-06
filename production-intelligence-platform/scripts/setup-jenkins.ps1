# Jenkins Setup Script for Windows
# This script helps configure Jenkins for the Production Intelligence Platform

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Jenkins Setup for Production Intelligence Platform" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Jenkins is installed
Write-Host "Checking Jenkins installation..." -ForegroundColor Yellow
$jenkinsUrl = Read-Host "Enter your Jenkins URL (e.g., http://localhost:8080)"

# Test Jenkins connectivity
try {
    $response = Invoke-WebRequest -Uri "$jenkinsUrl/api/json" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Jenkins is accessible" -ForegroundColor Green
} catch {
    Write-Host "✗ Cannot connect to Jenkins at $jenkinsUrl" -ForegroundColor Red
    Write-Host "Please ensure Jenkins is running and the URL is correct" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 1: Required Jenkins Plugins" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Please install the following plugins in Jenkins:" -ForegroundColor Yellow
Write-Host "1. Pipeline" -ForegroundColor White
Write-Host "2. Git" -ForegroundColor White
Write-Host "3. Docker Pipeline" -ForegroundColor White
Write-Host "4. AWS Steps" -ForegroundColor White
Write-Host "5. Kubernetes CLI" -ForegroundColor White
Write-Host "6. Maven Integration" -ForegroundColor White
Write-Host "7. NodeJS" -ForegroundColor White
Write-Host "8. Email Extension" -ForegroundColor White
Write-Host "9. SonarQube Scanner" -ForegroundColor White
Write-Host "10. OWASP Dependency-Check" -ForegroundColor White
Write-Host ""
Write-Host "Go to: Manage Jenkins → Plugins → Available Plugins" -ForegroundColor Cyan
$continue = Read-Host "Press Enter when plugins are installed..."

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 2: Configure Global Tools" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Configure the following tools in Jenkins:" -ForegroundColor Yellow
Write-Host "Go to: Manage Jenkins → Tools" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. JDK Installation:" -ForegroundColor White
Write-Host "   Name: JDK-17" -ForegroundColor Gray
Write-Host "   Install automatically: Yes" -ForegroundColor Gray
Write-Host "   Version: Java 17" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Maven Installation:" -ForegroundColor White
Write-Host "   Name: Maven-3.9" -ForegroundColor Gray
Write-Host "   Install automatically: Yes" -ForegroundColor Gray
Write-Host "   Version: 3.9.x" -ForegroundColor Gray
Write-Host ""
Write-Host "3. NodeJS Installation:" -ForegroundColor White
Write-Host "   Name: NodeJS-18" -ForegroundColor Gray
Write-Host "   Install automatically: Yes" -ForegroundColor Gray
Write-Host "   Version: 18.x" -ForegroundColor Gray
Write-Host ""
$continue = Read-Host "Press Enter when tools are configured..."

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 3: Configure Credentials" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Go to: Manage Jenkins → Credentials → System → Global credentials" -ForegroundColor Cyan
Write-Host ""

# AWS Credentials
Write-Host "1. AWS Credentials (ID: aws-credentials)" -ForegroundColor Yellow
$awsAccessKey = Read-Host "Enter AWS Access Key ID"
$awsSecretKey = Read-Host "Enter AWS Secret Access Key" -AsSecureString
$awsSecretKeyPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($awsSecretKey))
Write-Host "   ✓ AWS credentials captured" -ForegroundColor Green

# AWS Account ID
Write-Host ""
Write-Host "2. AWS Account ID (ID: aws-account-id)" -ForegroundColor Yellow
$awsAccountId = Read-Host "Enter AWS Account ID"
Write-Host "   ✓ AWS Account ID captured" -ForegroundColor Green

# Database Password
Write-Host ""
Write-Host "3. Database Password (ID: db-password)" -ForegroundColor Yellow
$dbPassword = Read-Host "Enter Database Password" -AsSecureString
Write-Host "   ✓ Database password captured" -ForegroundColor Green

# JWT Secret
Write-Host ""
Write-Host "4. JWT Secret (ID: jwt-secret)" -ForegroundColor Yellow
$jwtSecret = Read-Host "Enter JWT Secret (min 32 characters)" -AsSecureString
Write-Host "   ✓ JWT secret captured" -ForegroundColor Green

# GitHub Token
Write-Host ""
Write-Host "5. GitHub Token (ID: github-token)" -ForegroundColor Yellow
$githubToken = Read-Host "Enter GitHub Personal Access Token" -AsSecureString
Write-Host "   ✓ GitHub token captured" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Credentials Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Please add these credentials manually in Jenkins:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. AWS Credentials" -ForegroundColor White
Write-Host "   Kind: AWS Credentials" -ForegroundColor Gray
Write-Host "   ID: aws-credentials" -ForegroundColor Gray
Write-Host "   Access Key: $awsAccessKey" -ForegroundColor Gray
Write-Host "   Secret Key: [HIDDEN]" -ForegroundColor Gray
Write-Host ""
Write-Host "2. AWS Account ID" -ForegroundColor White
Write-Host "   Kind: Secret text" -ForegroundColor Gray
Write-Host "   ID: aws-account-id" -ForegroundColor Gray
Write-Host "   Secret: $awsAccountId" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Database Password" -ForegroundColor White
Write-Host "   Kind: Secret text" -ForegroundColor Gray
Write-Host "   ID: db-password" -ForegroundColor Gray
Write-Host "   Secret: [HIDDEN]" -ForegroundColor Gray
Write-Host ""
Write-Host "4. JWT Secret" -ForegroundColor White
Write-Host "   Kind: Secret text" -ForegroundColor Gray
Write-Host "   ID: jwt-secret" -ForegroundColor Gray
Write-Host "   Secret: [HIDDEN]" -ForegroundColor Gray
Write-Host ""
Write-Host "5. GitHub Token" -ForegroundColor White
Write-Host "   Kind: Secret text" -ForegroundColor Gray
Write-Host "   ID: github-token" -ForegroundColor Gray
Write-Host "   Secret: [HIDDEN]" -ForegroundColor Gray
Write-Host ""

$continue = Read-Host "Press Enter when credentials are added..."

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 4: Create Jenkins Pipeline Job" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Go to Jenkins Dashboard" -ForegroundColor White
Write-Host "2. Click 'New Item'" -ForegroundColor White
Write-Host "3. Enter name: 'production-intelligence-pipeline'" -ForegroundColor White
Write-Host "4. Select 'Pipeline' and click OK" -ForegroundColor White
Write-Host "5. In Pipeline section:" -ForegroundColor White
Write-Host "   - Definition: Pipeline script from SCM" -ForegroundColor Gray
Write-Host "   - SCM: Git" -ForegroundColor Gray
Write-Host "   - Repository URL: [Your Git Repository URL]" -ForegroundColor Gray
Write-Host "   - Credentials: Select github-token" -ForegroundColor Gray
Write-Host "   - Branch: */main" -ForegroundColor Gray
Write-Host "   - Script Path: Jenkinsfile" -ForegroundColor Gray
Write-Host "6. Click Save" -ForegroundColor White
Write-Host ""

$continue = Read-Host "Press Enter when pipeline job is created..."

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 5: Configure Environment Variables" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Go to: Manage Jenkins → System → Global properties" -ForegroundColor Cyan
Write-Host "Check 'Environment variables' and add:" -ForegroundColor Yellow
Write-Host ""
Write-Host "AWS_REGION = ap-south-1" -ForegroundColor Gray
Write-Host "K8S_NAMESPACE = production-intelligence" -ForegroundColor Gray
Write-Host ""

$continue = Read-Host "Press Enter when environment variables are configured..."

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "✓ Jenkins Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Push your code to Git repository" -ForegroundColor White
Write-Host "2. Run the pipeline: $jenkinsUrl/job/production-intelligence-pipeline/" -ForegroundColor White
Write-Host "3. Monitor the build progress" -ForegroundColor White
Write-Host ""
Write-Host "For Terraform setup, run: .\scripts\setup-terraform.ps1" -ForegroundColor Cyan
Write-Host ""
