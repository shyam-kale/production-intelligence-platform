# Setup Database for Production Intelligence Platform
$mysqlPath = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
$rootPassword = "Root@1234"

Write-Host "Setting up Production Intelligence Platform Database..." -ForegroundColor Cyan

# Execute SQL script
& $mysqlPath -u root -p"$rootPassword" -e "CREATE DATABASE IF NOT EXISTS pip_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
& $mysqlPath -u root -p"$rootPassword" -e "CREATE USER IF NOT EXISTS 'pip_user'@'localhost' IDENTIFIED BY 'SecurePipPassword123!';"
& $mysqlPath -u root -p"$rootPassword" -e "GRANT ALL PRIVILEGES ON pip_db.* TO 'pip_user'@'localhost';"
& $mysqlPath -u root -p"$rootPassword" -e "FLUSH PRIVILEGES;"

Write-Host ""
Write-Host "✓ Database 'pip_db' created successfully!" -ForegroundColor Green
Write-Host "✓ User 'pip_user' created with full privileges" -ForegroundColor Green
Write-Host ""
Write-Host "You can now start the backend application:" -ForegroundColor Yellow
Write-Host "  cd backend" -ForegroundColor White
Write-Host "  mvn spring-boot:run" -ForegroundColor White
