package com.platform.pip.service;

import com.platform.pip.application.service.IncidentDetectionEngine;
import com.platform.pip.domain.model.Alert;
import com.platform.pip.domain.model.Incident;
import com.platform.pip.domain.model.MetricSnapshot;
import com.platform.pip.domain.repository.AlertRepository;
import com.platform.pip.domain.repository.IncidentRepository;
import com.platform.pip.domain.repository.MetricRepository;
import com.platform.pip.infrastructure.aws.CloudWatchService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.*;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Collections;
import java.util.List;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class IncidentDetectionEngineTest {

    @Mock CloudWatchService cloudWatchService;
    @Mock IncidentRepository incidentRepository;
    @Mock MetricRepository   metricRepository;
    @Mock AlertRepository    alertRepository;

    @InjectMocks
    IncidentDetectionEngine engine;

    @BeforeEach
    void setup() {
        ReflectionTestUtils.setField(engine, "errThreshold", 5.0);
        ReflectionTestUtils.setField(engine, "latThreshold", 2000L);
        ReflectionTestUtils.setField(engine, "cpuThreshold", 85.0);
        ReflectionTestUtils.setField(engine, "memThreshold", 90.0);
    }

    @Test
    void detectForService_createsIncident_whenErrorRateExceedsThreshold() {
        // Given
        CloudWatchService.SystemHealth health =
            new CloudWatchService.SystemHealth(50.0, 60.0, 10.0, 500L, true);
        when(cloudWatchService.fetchHealth("api-gateway")).thenReturn(health);
        when(metricRepository.saveAll(anyList())).thenReturn(Collections.emptyList());
        when(incidentRepository.existsByCorrelationIdAndStatusIn(anyString(), anyList()))
            .thenReturn(false);

        Incident savedIncident = Incident.builder()
            .incidentUuid("test-uuid")
            .title("[HIGH] ERROR_SPIKE on api-gateway")
            .severity(Incident.Severity.HIGH)
            .type(Incident.IncidentType.ERROR_SPIKE)
            .build();
        when(incidentRepository.save(any(Incident.class))).thenReturn(savedIncident);
        when(alertRepository.save(any(Alert.class))).thenReturn(new Alert());

        // When
        engine.detectForService("api-gateway");

        // Then
        verify(incidentRepository, atLeastOnce()).save(argThat(inc ->
            inc.getType() == Incident.IncidentType.ERROR_SPIKE));
        verify(alertRepository, atLeastOnce()).save(any(Alert.class));
    }

    @Test
    void detectForService_skipsIncident_whenAlreadyOpen() {
        // Given
        CloudWatchService.SystemHealth health =
            new CloudWatchService.SystemHealth(50.0, 60.0, 10.0, 500L, true);
        when(cloudWatchService.fetchHealth("api-gateway")).thenReturn(health);
        when(metricRepository.saveAll(anyList())).thenReturn(Collections.emptyList());
        when(incidentRepository.existsByCorrelationIdAndStatusIn(anyString(), anyList()))
            .thenReturn(true); // already exists

        // When
        engine.detectForService("api-gateway");

        // Then
        verify(incidentRepository, never()).save(any(Incident.class));
    }

    @Test
    void detectForService_doesNothing_whenMetricsUnavailable() {
        // Given
        when(cloudWatchService.fetchHealth("api-gateway"))
            .thenReturn(new CloudWatchService.SystemHealth(0, 0, 0, 0, false));

        // When
        engine.detectForService("api-gateway");

        // Then
        verify(metricRepository, never()).saveAll(anyList());
        verify(incidentRepository, never()).save(any());
    }

    @Test
    void detectForService_createsCpuIncident_whenCpuExceedsThreshold() {
        // Given
        CloudWatchService.SystemHealth health =
            new CloudWatchService.SystemHealth(90.0, 60.0, 1.0, 500L, true);
        when(cloudWatchService.fetchHealth("api-gateway")).thenReturn(health);
        when(metricRepository.saveAll(anyList())).thenReturn(Collections.emptyList());
        when(incidentRepository.existsByCorrelationIdAndStatusIn(anyString(), anyList()))
            .thenReturn(false);

        Incident savedIncident = Incident.builder()
            .incidentUuid("test-uuid")
            .type(Incident.IncidentType.CPU_SPIKE)
            .severity(Incident.Severity.HIGH)
            .build();
        when(incidentRepository.save(any(Incident.class))).thenReturn(savedIncident);
        when(alertRepository.save(any(Alert.class))).thenReturn(new Alert());

        // When
        engine.detectForService("api-gateway");

        // Then
        verify(incidentRepository, atLeastOnce()).save(argThat(inc ->
            inc.getType() == Incident.IncidentType.CPU_SPIKE));
    }
}
