-- Production Intelligence Platform - Database Setup Script
-- Run this script in MySQL Workbench with root user

-- Create database
CREATE DATABASE IF NOT EXISTS pip_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Create user (if not exists)
CREATE USER IF NOT EXISTS 'pip_user'@'localhost' IDENTIFIED BY 'SecurePipPassword123!';

-- Grant privileges
GRANT ALL PRIVILEGES ON pip_db.* TO 'pip_user'@'localhost';
FLUSH PRIVILEGES;

-- Use the database
USE pip_db;

-- Show confirmation
SELECT 'Database pip_db created successfully!' AS Status;
SELECT 'User pip_user created with full privileges' AS Status;
SELECT 'You can now start the Spring Boot application' AS Status;
