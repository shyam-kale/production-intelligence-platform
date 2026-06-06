# Production Intelligence Platform - Windows Setup Script
# PowerShell version for Windows users

$ErrorActionPreference = "Stop"

# Colors
function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) {
        Write-Output $args
    }
    $host.UI.RawUI.ForegroundColor = $fc
}

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║   Production Intelligence Platform - Setup Script         ║" -ForegroundColor Blue
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""

Write-Host "Detected OS: " -NoNewline
Write-ColorOutput Green "Windows"
Write-Host ""

# Function to check if command exists
function Test-CommandExists {
    param($command)
    $null = Get-Command $command -ErrorAction SilentlyContinue
    return $?
}

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow
Write-Host ""

$missingDeps = @()

# Check Docker
if (Test-CommandExists docker) {
    $dockerVersion = docker --version
    Write-Host "✓ Docker installed: $dockerVersion" -ForegroundColor Green
} else {
    Write-Host "✗ Docker not found" -ForegroundColor Red
    $missingDeps += "docker"
}

# Check Docker Compose
if (Test-CommandExists docker-compose) {
    Write-Host "✓ Docker Compose installed" -ForegroundColor Green
} elseif (docker compose version 2>$null) {
    Write-Host "✓ Docker Compose (plugin) installed" -ForegroundColor Green
} else {
    Write-Host "✗ Docker Compose not found" -ForegroundColor Red
    $missingDeps += "docker-compose"
}

# Check Java (optional)
if (Test-CommandExists java) {
    $javaVersion = java -version 2>&1 | Select-String "version" | ForEach-Object { $_ -replace '.*version "(\d+).*', '$1' }
    if ([int]$javaVersion -ge 17) {
        Write-Host "✓ Java $javaVersion installed" -ForegroundColor Green
    } else {
        Write-Host "⚠ Java $javaVersion found (Java 17+ recommended)" -ForegroundColor Yellow
    }
} else {
    Write-Host "⚠ Java not found (optional for development)" -ForegroundColor Yellow
}

# Check Maven (optional)
if (Test-CommandExists mvn) {
    $mavenVersion = mvn --version | Select-Object -First 1
    Write-Host "✓ Maven installed: $mavenVersion" -ForegroundColor Green
} else {
    Write-Host "⚠ Maven not found (optional for development)" -ForegroundColor Yellow
}

# Check Node.js (optional)
if (Test-CommandExists node) {
    $nodeVersion = node --version
    Write-Host "✓ Node.js $nodeVersion installed" -ForegroundColor Green
} else {
    Write-Host "⚠ Node.js not found (optional for development)" -ForegroundColor Yellow
}

Write-Host ""

# Exit if critical dependencies missing
if ($missingDeps.Count -gt 0) {
    Write-Host "Missing critical dependencies: $($missingDeps -join ', ')" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install Docker Desktop from: https://www.docker.com/products/docker-desktop"
    Write-Host ""
    exit 1
}

# Create .env file if it doesn't exist
if (-not (Test-Path .env)) {
    Write-Host "Creating .env file from template..." -ForegroundColor Yellow
    Copy-Item .env.example .env
    
    # Generate random JWT secret
    $bytes = New-Object byte[] 32
    [Security.Cryptography.RNGCryptoServiceProvider]::Create().GetBytes($bytes)
    $jwtSecret = [Convert]::ToBase64String($bytes)
    
    (Get-Content .env) -replace 'JWT_SECRET=.*', "JWT_SECRET=$jwtSecret" | Set-Content .env
    
    Write-Host "✓ Generated secure JWT secret" -ForegroundColor Green
    Write-Host "✓ Created .env file" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host "✓ .env file already exists" -ForegroundColor Green
    Write-Host ""
}

# Validate .env file
Write-Host "Validating configuration..." -ForegroundColor Yellow

$envContent = Get-Content .env | Where-Object { $_ -match '=' }
$envVars = @{}
foreach ($line in $envContent) {
    if ($line -match '^([^=]+)=(.*)$') {
        $envVars[$matches[1]] = $matches[2]
    }
}

$validationErrors = @()

if ($envVars['JWT_SECRET'].Length -lt 32) {
    $validationErrors += "JWT_SECRET must be at least 32 characters"
}

if ([string]::IsNullOrEmpty($envVars['DB_PASSWORD']) -or $envVars['DB_PASSWORD'] -eq 'change_me_in_production') {
    Write-Host "⚠ Using default DB_PASSWORD (change for production)" -ForegroundColor Yellow
}

if ($validationErrors.Count -gt 0) {
    Write-Host "Configuration errors:" -ForegroundColor Red
    foreach ($error in $validationErrors) {
        Write-Host "  ✗ $error" -ForegroundColor Red
    }
    Write-Host ""
    exit 1
}

Write-Host "✓ Configuration valid" -ForegroundColor Green
Write-Host ""

# Ask user what to do
Write-Host "What would you like to do?" -ForegroundColor Blue
Write-Host "  1) Start with Docker Compose (recommended for quick start)"
Write-Host "  2) Build Docker images only"
Write-Host "  3) Setup development environment"
Write-Host "  4) Run tests"
Write-Host "  5) Exit"
Write-Host ""
$choice = Read-Host "Enter choice [1-5]"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Starting application with Docker Compose..." -ForegroundColor Yellow
        Write-Host ""
        
        # Check if containers are already running
        $running = docker-compose ps 2>$null | Select-String "Up"
        if ($running) {
            Write-Host "Containers already running. Stopping first..." -ForegroundColor Yellow
            docker-compose down
        }
        
        # Start services
        docker-compose up -d
        
        Write-Host ""
        Write-Host "✓ Application started successfully!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Access the application:" -ForegroundColor Blue
        Write-Host "  Frontend:  " -NoNewline
        Write-Host "http://localhost" -ForegroundColor Green
        Write-Host "  Backend:   " -NoNewline
        Write-Host "http://localhost:8080" -ForegroundColor Green
        Write-Host "  API Docs:  " -NoNewline
        Write-Host "http://localhost:8080/actuator" -ForegroundColor Green
        Write-Host ""
        Write-Host "Default credentials:" -ForegroundColor Blue
        Write-Host "  Username: " -NoNewline
        Write-Host "admin" -ForegroundColor Green
        Write-Host "  Password: " -NoNewline
        Write-Host "Admin@123" -ForegroundColor Green
        Write-Host ""
        Write-Host "View logs: " -NoNewline -ForegroundColor Yellow
        Write-Host "docker-compose logs -f"
        Write-Host "Stop:      " -NoNewline -ForegroundColor Yellow
        Write-Host "docker-compose down"
        Write-Host ""
    }
    
    "2" {
        Write-Host ""
        Write-Host "Building Docker images..." -ForegroundColor Yellow
        Write-Host ""
        docker-compose build
        Write-Host ""
        Write-Host "✓ Images built successfully!" -ForegroundColor Green
        Write-Host ""
    }
    
    "3" {
        Write-Host ""
        Write-Host "Setting up development environment..." -ForegroundColor Yellow
        Write-Host ""
        
        # Start only MySQL
        docker-compose up -d mysql
        Write-Host "✓ MySQL started" -ForegroundColor Green
        
        # Wait for MySQL to be ready
        Write-Host "Waiting for MySQL to be ready..." -ForegroundColor Yellow
        Start-Sleep -Seconds 10
        
        # Setup backend
        if (Test-CommandExists mvn) {
            Write-Host ""
            Write-Host "Installing backend dependencies..." -ForegroundColor Yellow
            Push-Location backend
            mvn clean install -DskipTests
            Pop-Location
            Write-Host "✓ Backend dependencies installed" -ForegroundColor Green
        }
        
        # Setup frontend
        if (Test-CommandExists npm) {
            Write-Host ""
            Write-Host "Installing frontend dependencies..." -ForegroundColor Yellow
            Push-Location frontend
            npm install
            Pop-Location
            Write-Host "✓ Frontend dependencies installed" -ForegroundColor Green
        }
        
        Write-Host ""
        Write-Host "✓ Development environment ready!" -ForegroundColor Green
        Write-Host ""
        Write-Host "To start development:" -ForegroundColor Blue
        Write-Host "  Backend:  " -NoNewline
        Write-Host "cd backend && mvn spring-boot:run" -ForegroundColor Yellow
        Write-Host "  Frontend: " -NoNewline
        Write-Host "cd frontend && npm run dev" -ForegroundColor Yellow
        Write-Host ""
    }
    
    "4" {
        Write-Host ""
        Write-Host "Running tests..." -ForegroundColor Yellow
        Write-Host ""
        
        if (Test-CommandExists mvn) {
            Push-Location backend
            mvn test
            Pop-Location
        } else {
            Write-Host "Maven not found. Cannot run tests." -ForegroundColor Red
            exit 1
        }
    }
    
    "5" {
        Write-Host "Exiting..."
        exit 0
    }
    
    default {
        Write-Host "Invalid choice" -ForegroundColor Red
        exit 1
    }
}
