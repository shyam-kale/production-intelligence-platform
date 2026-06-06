package com.platform.pip.service;

import com.platform.pip.application.service.DeploymentSafetyAnalyzer;
import com.platform.pip.infrastructure.aws.CloudWatchService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.*;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class DeploymentSafetyAnalyzerTest {

    @Mock CloudWatchService cloudWatchService;
    @InjectMocks DeploymentSafetyAnalyzer analyzer;

    @BeforeEach
    void setup() {
        ReflectionTestUtils.setField(analyzer, "safeErr", 1.0);
        ReflectionTestUtils.setField(analyzer, "riskyErr", 3.0);
        ReflectionTestUtils.setField(analyzer, "safeCpu", 60.0);
        ReflectionTestUtils.setField(analyzer, "riskyCpu", 75.0);
        ReflectionTestUtils.setField(analyzer, "safeMem", 70.0);
        ReflectionTestUtils.setField(analyzer, "riskyMem", 85.0);
    }

    @Test
    void analyze_returnsSafe_whenAllMetricsWithinThresholds() {
        // Given
        CloudWatchService.SystemHealth health =
            new CloudWatchService.SystemHealth(50.0, 60.0, 0.5, 1000L, true);
        when(cloudWatchService.fetchHealth("api-gateway")).thenReturn(health);

        // When
        DeploymentSafetyAnalyzer.SafetyResult result = analyzer.analyze("api-gateway");

        // Then
        assertThat(result.decision()).isEqualTo(DeploymentSafetyAnalyzer.Decision.SAFE);
        assertThat(result.riskScore()).isLessThan(20);
    }

    @Test
    void analyze_returnsRisky_whenMetricsElevated() {
        // Given
        CloudWatchService.SystemHealth health =
            new CloudWatchService.SystemHealth(65.0, 75.0, 2.0, 2500L, true);
        when(cloudWatchService.fetchHealth("api-gateway")).thenReturn(health);

        // When
        DeploymentSafetyAnalyzer.SafetyResult result = analyzer.analyze("api-gateway");

        // Then
        assertThat(result.decision()).isEqualTo(DeploymentSafetyAnalyzer.Decision.RISKY);
        assertThat(result.riskScore()).isGreaterThanOrEqualTo(20);
    }

    @Test
    void analyze_returnsBlocked_whenMetricsCritical() {
        // Given
        CloudWatchService.SystemHealth health =
            new CloudWatchService.SystemHealth(80.0, 90.0, 5.0, 6000L, true);
        when(cloudWatchService.fetchHealth("api-gateway")).thenReturn(health);

        // When
        DeploymentSafetyAnalyzer.SafetyResult result = analyzer.analyze("api-gateway");

        // Then
        assertThat(result.decision()).isEqualTo(DeploymentSafetyAnalyzer.Decision.BLOCKED);
        assertThat(result.riskScore()).isGreaterThanOrEqualTo(60);
    }

    @Test
    void analyze_returnsBlocked_whenMetricsUnavailable() {
        // Given
        when(cloudWatchService.fetchHealth("api-gateway"))
            .thenReturn(new CloudWatchService.SystemHealth(0, 0, 0, 0, false));

        // When
        DeploymentSafetyAnalyzer.SafetyResult result = analyzer.analyze("api-gateway");

        // Then
        assertThat(result.decision()).isEqualTo(DeploymentSafetyAnalyzer.Decision.BLOCKED);
        assertThat(result.metricsAvailable()).isFalse();
    }
}
