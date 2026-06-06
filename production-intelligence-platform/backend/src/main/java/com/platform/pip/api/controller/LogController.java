package com.platform.pip.api.controller;

import com.platform.pip.application.service.LogAnalysisService;
import jakarta.validation.constraints.NotBlank;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/logs")
@RequiredArgsConstructor
public class LogController {

    private final LogAnalysisService logAnalysisService;

    @GetMapping("/trace/{correlationId}")
    public ResponseEntity<LogAnalysisService.TraceResult> trace(
        @PathVariable @NotBlank String correlationId
    ) {
        return ResponseEntity.ok(logAnalysisService.traceByCorrelationId(correlationId));
    }

    @GetMapping("/errors")
    public ResponseEntity<LogAnalysisService.ErrorSummary> analyzeErrors() {
        return ResponseEntity.ok(logAnalysisService.analyzeErrors());
    }
}
