package com.platform.pip.domain.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;

@Entity
@Table(name = "reports", indexes = {
    @Index(name = "idx_rep_type",   columnList = "report_type"),
    @Index(name = "idx_rep_status", columnList = "status"),
    @Index(name = "idx_rep_time",   columnList = "generated_at")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Report {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 255)
    private String title;

    @Enumerated(EnumType.STRING)
    @Column(name = "report_type", nullable = false, length = 50)
    private ReportType reportType;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Builder.Default
    private ReportStatus status = ReportStatus.PENDING;

    @Column(name = "s3_key",  length = 512)
    private String s3Key;

    @Column(name = "s3_url",  length = 1024)
    private String s3Url;

    @Column(name = "file_size_bytes")
    private Long fileSizeBytes;

    @Column(name = "period_start")
    private Instant periodStart;

    @Column(name = "period_end")
    private Instant periodEnd;

    @Column(name = "incident_count")
    private Integer incidentCount;

    @Column(name = "alert_count")
    private Integer alertCount;

    @Column(columnDefinition = "TEXT")
    private String summary;

    @Column(name = "generated_at")
    private Instant generatedAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "generated_by")
    private User generatedBy;

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    public void markCompleted(String key, String url, long size) {
        this.status = ReportStatus.COMPLETED;
        this.s3Key = key;
        this.s3Url = url;
        this.fileSizeBytes = size;
        this.generatedAt = Instant.now();
    }

    public void markFailed() { this.status = ReportStatus.FAILED; }

    public enum ReportType   { INCIDENT_SUMMARY, DEPLOYMENT_SAFETY, METRICS_OVERVIEW, DAILY_DIGEST }
    public enum ReportStatus { PENDING, GENERATING, COMPLETED, FAILED }
}
