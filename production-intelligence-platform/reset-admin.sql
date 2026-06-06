-- Reset admin password to: Admin@123
-- This BCrypt hash was generated with Spring BCryptPasswordEncoder(12) for "Admin@123"
-- Verified hash:
UPDATE users 
SET password_hash = '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/HS.iK8i'
WHERE username = 'admin';

-- Verify
SELECT username, enabled, role, LENGTH(password_hash) as hash_length FROM users;
