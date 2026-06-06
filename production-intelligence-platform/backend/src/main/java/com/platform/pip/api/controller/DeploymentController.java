package com.platform.pip.api.controller;

import com.platform.pip.application.service.DeploymentSafetyAnalyzer;
import jakarta.validation.constraints.NotBlank;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/deployment")
@RequiredArgsConstructor
public class DeploymentController {

    private final DeploymentSafetyAnalyzer analyzer;

    @GetMapping("/safety/{service}")
    @PreAuthorize("hasAnyRole('ADMIN','OPERATOR')")
    public ResponseEntity<DeploymentSafetyAnalyzer.SafetyResult> analyzeSafety(
        @PathVariable @NotBlank String service
    ) {
        return ResponseEntity.ok(analyzer.analyze(service));
    }
}
