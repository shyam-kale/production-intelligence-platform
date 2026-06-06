-- V2: Seed default admin user
-- Password: Admin@123 (BCrypt hash, change immediately in production)
INSERT INTO users (username, email, password_hash, full_name, role, enabled)
VALUES (
    'admin',
    'admin@pip.local',
    '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/HS.iK8i',
    'Platform Admin',
    'ADMIN',
    TRUE
) ON DUPLICATE KEY UPDATE username = username;
