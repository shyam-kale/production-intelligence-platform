package com.platform.pip.domain.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "incidents", indexes = {
    @Index(name = "idx_inc_status",   columnList = "status"),
    @Index(name = "idx_inc_severity", columnList = "severity"),
    @Index(name = "idx_inc_detected", columnList = "detected_at"),
    @Index(name = "idx_inc_corr",     columnList = "correlation_id")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Incident {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "incident_uuid", nullable = false, unique = true, length = 36)
    @Builder.Default
    private String incidentUuid = UUID.randomUUID().toString();

    @Column(nullable = false, length = 255)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private Severity severity;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Builder.Default
    private IncidentStatus status = IncidentStatus.OPEN;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 50)
    private IncidentType type;

    @Column(length = 100)
    private String source;

    @Column(name = "correlation_id", length = 100)
    private String correlationId;

    @Column(name = "error_rate")
    private Double errorRate;

    @Column(name = "latency_ms")
    private Long latencyMs;

    @Column(name = "affected_service", length = 100)
    private String affectedService;

    @Column(name = "root_cause", columnDefinition = "TEXT")
    private String rootCause;

    @Column(name = "resolution_notes", columnDefinition = "TEXT")
    private String resolutionNotes;

    @Column(name = "detected_at", nullable = false)
    private Instant detectedAt;

    @Column(name = "resolved_at")
    private Instant resolvedAt;

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at")
    private Instant updatedAt;

    public void resolve(String notes) {
        this.status = IncidentStatus.RESOLVED;
        this.resolvedAt = Instant.now();
        this.resolutionNotes = notes;
    }

    public void acknowledge() {
        if (this.status == IncidentStatus.OPEN) this.status = IncidentStatus.ACKNOWLEDGED;
    }

    public boolean isActive() {
        return status == IncidentStatus.OPEN || status == IncidentStatus.ACKNOWLEDGED;
    }

    public enum Severity       { LOW, MEDIUM, HIGH, CRITICAL }
    public enum IncidentStatus { OPEN, ACKNOWLEDGED, RESOLVED, CLOSED }
    public enum IncidentType   {
        ERROR_SPIKE, HIGH_LATENCY, CPU_SPIKE, MEMORY_PRESSURE,
        SERVICE_DOWN, ANOMALY, DEPLOYMENT_FAILURE
    }
}
