# Terraform Setup Script for Windows
# This script helps initialize and configure Terraform for the Production Intelligence Platform

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Terraform Setup for Production Intelligence Platform" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Terraform is installed
Write-Host "Checking Terraform installation..." -ForegroundColor Yellow
try {
    $tfVersion = terraform version
    Write-Host "✓ Terraform is installed" -ForegroundColor Green
    Write-Host $tfVersion -ForegroundColor Gray
} catch {
    Write-Host "✗ Terraform is not installed" -ForegroundColor Red
    Write-Host "Please install Terraform from: https://www.terraform.io/downloads" -ForegroundColor Yellow
    exit 1
}

# Check if AWS CLI is installed
Write-Host ""
Write-Host "Checking AWS CLI installation..." -ForegroundColor Yellow
try {
    $awsVersion = aws --version
    Write-Host "✓ AWS CLI is installed" -ForegroundColor Green
    Write-Host $awsVersion -ForegroundColor Gray
} catch {
    Write-Host "✗ AWS CLI is not installed" -ForegroundColor Red
    Write-Host "Please install AWS CLI from: https://aws.amazon.com/cli/" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 1: Configure AWS Credentials" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if AWS credentials are configured
try {
    $awsIdentity = aws sts get-caller-identity 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ AWS credentials are configured" -ForegroundColor Green
        Write-Host $awsIdentity -ForegroundColor Gray
    } else {
        throw "AWS credentials not configured"
    }
} catch {
    Write-Host "✗ AWS credentials are not configured" -ForegroundColor Red
    Write-Host ""
    Write-Host "Configuring AWS credentials..." -ForegroundColor Yellow
    aws configure
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 2: Create S3 Bucket for Terraform State" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$bucketName = "pip-terraform-state-shyam"
$region = "ap-south-1"

Write-Host "Creating S3 bucket: $bucketName" -ForegroundColor Yellow

# Check if bucket exists
$bucketExists = aws s3 ls s3://$bucketName 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ S3 bucket already exists" -ForegroundColor Green
} else {
    # Create bucket
    aws s3api create-bucket --bucket $bucketName --region $region --create-bucket-configuration LocationConstraint=$region
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ S3 bucket created successfully" -ForegroundColor Green
        
        # Enable versioning
        aws s3api put-bucket-versioning --bucket $bucketName --versioning-configuration Status=Enabled
        Write-Host "✓ Versioning enabled" -ForegroundColor Green
        
        # Enable encryption
        aws s3api put-bucket-encryption --bucket $bucketName --server-side-encryption-configuration '{\"Rules\":[{\"ApplyServerSideEncryptionByDefault\":{\"SSEAlgorithm\":\"AES256\"}}]}'
        Write-Host "✓ Encryption enabled" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to create S3 bucket" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 3: Create DynamoDB Table for State Locking" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$tableName = "pip-terraform-locks"

Write-Host "Creating DynamoDB table: $tableName" -ForegroundColor Yellow

# Check if table exists
$tableExists = aws dynamodb describe-table --table-name $tableName --region $region 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ DynamoDB table already exists" -ForegroundColor Green
} else {
    # Create table
    aws dynamodb create-table `
        --table-name $tableName `
        --attribute-definitions AttributeName=LockID,AttributeType=S `
        --key-schema AttributeName=LockID,KeyType=HASH `
        --billing-mode PAY_PER_REQUEST `
        --region $region
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ DynamoDB table created successfully" -ForegroundColor Green
        Write-Host "Waiting for table to be active..." -ForegroundColor Yellow
        aws dynamodb wait table-exists --table-name $tableName --region $region
        Write-Host "✓ Table is active" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to create DynamoDB table" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 4: Initialize Terraform" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$terraformDir = Join-Path $PSScriptRoot "..\terraform"
Set-Location $terraformDir

Write-Host "Initializing Terraform in: $terraformDir" -ForegroundColor Yellow
terraform init

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Terraform initialized successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Terraform initialization failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 5: Select Environment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Available environments:" -ForegroundColor Yellow
Write-Host "1. dev" -ForegroundColor White
Write-Host "2. production" -ForegroundColor White
Write-Host ""

$envChoice = Read-Host "Select environment (1 or 2)"

switch ($envChoice) {
    "1" { $environment = "dev" }
    "2" { $environment = "production" }
    default { 
        Write-Host "Invalid choice. Defaulting to dev" -ForegroundColor Yellow
        $environment = "dev"
    }
}

Write-Host ""
Write-Host "Creating/Selecting workspace: $environment" -ForegroundColor Yellow
terraform workspace new $environment 2>$null
terraform workspace select $environment

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Workspace '$environment' selected" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to select workspace" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 6: Terraform Plan" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Running Terraform plan for $environment environment..." -ForegroundColor Yellow
Write-Host ""

# Prompt for database password
$dbPassword = Read-Host "Enter database password for RDS" -AsSecureString
$dbPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($dbPassword))

terraform plan -var-file="environments/$environment.tfvars" -var="db_password=$dbPasswordPlain" -out=tfplan

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ Terraform plan completed successfully" -ForegroundColor Green
    Write-Host ""
    Write-Host "Plan saved to: tfplan" -ForegroundColor Gray
} else {
    Write-Host "✗ Terraform plan failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 7: Apply Terraform Changes" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Review the plan above carefully." -ForegroundColor Yellow
Write-Host ""
$applyConfirm = Read-Host "Do you want to apply these changes? (yes/no)"

if ($applyConfirm -eq "yes") {
    Write-Host ""
    Write-Host "Applying Terraform changes..." -ForegroundColor Yellow
    terraform apply tfplan
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✓ Terraform apply completed successfully" -ForegroundColor Green
        
        # Show outputs
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "Terraform Outputs" -ForegroundColor Cyan
        Write-Host "========================================" -ForegroundColor Cyan
        terraform output
    } else {
        Write-Host "✗ Terraform apply failed" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Terraform apply skipped" -ForegroundColor Yellow
    Write-Host "You can apply later using: terraform apply tfplan" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "✓ Terraform Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Useful Terraform Commands:" -ForegroundColor Yellow
Write-Host "  terraform plan -var-file='environments/$environment.tfvars'" -ForegroundColor Gray
Write-Host "  terraform apply -var-file='environments/$environment.tfvars'" -ForegroundColor Gray
Write-Host "  terraform destroy -var-file='environments/$environment.tfvars'" -ForegroundColor Gray
Write-Host "  terraform output" -ForegroundColor Gray
Write-Host "  terraform state list" -ForegroundColor Gray
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Note down the Terraform outputs (RDS endpoint, S3 bucket, etc.)" -ForegroundColor White
Write-Host "2. Update your application configuration with these values" -ForegroundColor White
Write-Host "3. For ArgoCD setup, run: .\scripts\setup-argocd.ps1" -ForegroundColor White
Write-Host ""
