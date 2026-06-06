# Start Production Intelligence Platform Backend
# This script sets the correct environment variables and starts the Spring Boot application

Write-Host "Starting Production Intelligence Platform Backend..." -ForegroundColor Cyan
Write-Host ""

# Set environment variables
$env:DB_USERNAME = "root"
$env:DB_PASSWORD = "Root@1234"
$env:DB_HOST = "localhost"
$env:DB_NAME = "pip_db"
$env:JWT_SECRET = "production-intelligence-jwt-secret-key-2026-secure-random-string-256bit"
$env:SERVER_PORT = "9090"

# Navigate to backend directory
Set-Location backend

Write-Host "Environment configured:" -ForegroundColor Green
Write-Host "  Database: $env:DB_NAME@$env:DB_HOST" -ForegroundColor White
Write-Host "  User: $env:DB_USERNAME" -ForegroundColor White
Write-Host ""
Write-Host "Starting Spring Boot application..." -ForegroundColor Yellow
Write-Host "This will take about 20-30 seconds..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Once started, the application will be available at:" -ForegroundColor Green
Write-Host "  http://localhost:8080" -ForegroundColor Cyan
Write-Host "  http://localhost:8080/actuator/health" -ForegroundColor Cyan
Write-Host ""
Write-Host "Press Ctrl+C to stop the application" -ForegroundColor Yellow
Write-Host ""

# Start the application
mvn spring-boot:run
