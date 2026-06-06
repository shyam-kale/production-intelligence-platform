package com.platform.pip.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
public class HomeController {

    @GetMapping("/")
    public ResponseEntity<Map<String, Object>> home() {
        Map<String, Object> info = new LinkedHashMap<>();
        info.put("application", "Production Intelligence Platform");
        info.put("version", "1.0.0");
        info.put("status", "RUNNING");
        info.put("timestamp", Instant.now().toString());
        info.put("endpoints", Map.of(
            "health",     "GET  /actuator/health",
            "login",      "POST /api/v1/auth/login",
            "incidents",  "GET  /api/v1/incidents  (requires JWT)",
            "deployment", "GET  /api/v1/deployment/safety/{service}  (requires JWT)",
            "logs",       "GET  /api/v1/logs/errors  (requires JWT)",
            "reports",    "GET  /api/v1/reports  (requires JWT)"
        ));
        info.put("defaultCredentials", Map.of(
            "username", "admin",
            "password", "Admin@123"
        ));
        return ResponseEntity.ok(info);
    }
}
