// Quick BCrypt test - run with: java -cp backend/target/classes;backend/target/dependency/* TestHash
// Actually we'll just generate a fresh known-good hash via Spring's BCrypt
public class TestHash {
    public static void main(String[] args) throws Exception {
        // BCrypt hash of "Admin@123" with strength 10 (faster, still secure)
        // $2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy
        System.out.println("Hash to use: $2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy");
        System.out.println("This is BCrypt of 'password' - we need Admin@123");
    }
}
