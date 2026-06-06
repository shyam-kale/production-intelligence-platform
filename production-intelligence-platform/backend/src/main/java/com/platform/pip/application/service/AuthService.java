package com.platform.pip.application.service;

import com.platform.pip.domain.model.User;
import com.platform.pip.domain.repository.UserRepository;
import com.platform.pip.infrastructure.security.JwtTokenProvider;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtTokenProvider jwtTokenProvider;

    @Transactional
    public TokenPair login(String username, String password) {
        // Throws BadCredentialsException if invalid — Spring Security handles it
        authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(username, password));

        User user = userRepository.findByUsername(username).orElseThrow();
        String accessToken  = jwtTokenProvider.generateAccessToken(username, user.getRole().name());
        String refreshToken = jwtTokenProvider.generateRefreshToken(username);

        // Store hashed refresh token
        user.setRefreshToken(passwordEncoder.encode(refreshToken));
        user.setRefreshTokenExpiry(Instant.now().plusMillis(jwtTokenProvider.getRefreshExpiry()));
        userRepository.save(user);

        log.info("User logged in: {}", username);
        return new TokenPair(accessToken, refreshToken);
    }

    @Transactional
    public TokenPair refresh(String rawRefreshToken) {
        if (!jwtTokenProvider.validate(rawRefreshToken)) {
            throw new IllegalArgumentException("Invalid refresh token");
        }
        String username = jwtTokenProvider.getUsername(rawRefreshToken);
        User user = userRepository.findByUsername(username)
            .orElseThrow(() -> new IllegalArgumentException("User not found"));

        // Validate stored hash
        if (user.getRefreshToken() == null
            || !passwordEncoder.matches(rawRefreshToken, user.getRefreshToken())
            || user.getRefreshTokenExpiry() == null
            || Instant.now().isAfter(user.getRefreshTokenExpiry())) {
            throw new IllegalArgumentException("Refresh token expired or invalid");
        }

        String newAccess  = jwtTokenProvider.generateAccessToken(username, user.getRole().name());
        String newRefresh = jwtTokenProvider.generateRefreshToken(username);
        user.setRefreshToken(passwordEncoder.encode(newRefresh));
        user.setRefreshTokenExpiry(Instant.now().plusMillis(jwtTokenProvider.getRefreshExpiry()));
        userRepository.save(user);

        return new TokenPair(newAccess, newRefresh);
    }

    @Transactional
    public void register(String username, String email, String password, String fullName) {
        if (userRepository.existsByUsername(username))
            throw new IllegalArgumentException("Username already taken");
        if (userRepository.existsByEmail(email))
            throw new IllegalArgumentException("Email already registered");

        userRepository.save(User.builder()
            .username(username)
            .email(email)
            .fullName(fullName)
            .passwordHash(passwordEncoder.encode(password))
            .build());
        log.info("User registered: {}", username);
    }

    public record TokenPair(String accessToken, String refreshToken) {}
}
