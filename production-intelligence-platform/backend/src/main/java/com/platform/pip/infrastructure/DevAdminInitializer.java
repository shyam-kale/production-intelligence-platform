package com.platform.pip.infrastructure;

import com.platform.pip.domain.model.User;
import com.platform.pip.domain.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Ensures the default admin user always has the correct password on startup.
 * This guarantees login works regardless of what hash is in the DB.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class DevAdminInitializer implements ApplicationRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    private static final String ADMIN_USERNAME = "admin";
    private static final String ADMIN_PASSWORD = "Admin@123";

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        userRepository.findByUsername(ADMIN_USERNAME).ifPresentOrElse(
            user -> {
                // Always re-encode to ensure the hash is correct
                user.setPasswordHash(passwordEncoder.encode(ADMIN_PASSWORD));
                user.setEnabled(true);
                userRepository.save(user);
                log.info("Admin password synchronized on startup");
            },
            () -> {
                // Create admin if not exists
                User admin = User.builder()
                    .username(ADMIN_USERNAME)
                    .email("admin@pip.local")
                    .fullName("Platform Admin")
                    .passwordHash(passwordEncoder.encode(ADMIN_PASSWORD))
                    .role(User.Role.ADMIN)
                    .enabled(true)
                    .build();
                userRepository.save(admin);
                log.info("Admin user created on startup");
            }
        );
    }
}
