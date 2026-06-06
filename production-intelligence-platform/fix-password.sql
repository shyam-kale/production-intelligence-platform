-- BCrypt hash for password: Admin@123  (strength 12)
UPDATE users 
SET password_hash = '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/HS.iK8i'
WHERE username = 'admin';

SELECT username, LEFT(password_hash, 7) as prefix, LENGTH(password_hash) as hash_len FROM users;
