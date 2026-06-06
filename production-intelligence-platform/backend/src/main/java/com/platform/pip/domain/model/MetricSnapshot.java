package com.platform.pip.domain.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;

@Entity
@Table(name = "metrics", indexes = {
    @Index(name = "idx_met_svc_time", columnList = "service_name, recorded_at"),
    @Index(name = "idx_met_type",     columnList = "metric_type")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class MetricSnapshot {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "service_name", nullable = false, length = 100)
    private String serviceName;

    @Enumerated(EnumType.STRING)
    @Column(name = "metric_type", nullable = false, length = 50)
    private MetricType metricType;

    @Column(nullable = false)
    private Double value;

    @Column(length = 30)
    private String unit;

    @Column(name = "recorded_at", nullable = false)
    private Instant recordedAt;

    @Builder.Default
    @Column(length = 50)
    private String source = "CLOUDWATCH";

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    public enum MetricType {
        CPU_UTILIZATION, MEMORY_UTILIZATION, ERROR_RATE,
        LATENCY_P50, LATENCY_P95, LATENCY_P99,
        REQUEST_COUNT, ERROR_COUNT, AVAILABILITY
    }
}
