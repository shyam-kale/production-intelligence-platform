-- Production Intelligence Platform - Initial Schema
-- V1: Create all tables with proper indexes and constraints

CREATE TABLE IF NOT EXISTS users (
    id                   BIGINT AUTO_INCREMENT PRIMARY KEY,
    username             VARCHAR(50)  NOT NULL UNIQUE,
    email                VARCHAR(100) NOT NULL UNIQUE,
    password_hash        VARCHAR(255) NOT NULL,
    full_name            VARCHAR(100),
    role                 ENUM('ADMIN','OPERATOR','VIEWER') NOT NULL DEFAULT 'VIEWER',
    enabled              BOOLEAN NOT NULL DEFAULT TRUE,
    refresh_token        VARCHAR(512),
    refresh_token_expiry DATETIME(6),
    created_at           DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at           DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    INDEX idx_users_email    (email),
    INDEX idx_users_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS incidents (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    incident_uuid    VARCHAR(36)  NOT NULL UNIQUE,
    title            VARCHAR(255) NOT NULL,
    description      TEXT,
    severity         ENUM('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL,
    status           ENUM('OPEN','ACKNOWLEDGED','RESOLVED','CLOSED') NOT NULL DEFAULT 'OPEN',
    type             ENUM('ERROR_SPIKE','HIGH_LATENCY','CPU_SPIKE','MEMORY_PRESSURE',
                          'SERVICE_DOWN','ANOMALY','DEPLOYMENT_FAILURE') NOT NULL,
    source           VARCHAR(100),
    correlation_id   VARCHAR(100),
    error_rate       DOUBLE,
    latency_ms       BIGINT,
    affected_service VARCHAR(100),
    root_cause       TEXT,
    resolution_notes TEXT,
    detected_at      DATETIME(6) NOT NULL,
    resolved_at      DATETIME(6),
    created_at       DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at       DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    INDEX idx_inc_status   (status),
    INDEX idx_inc_severity (severity),
    INDEX idx_inc_detected (detected_at),
    INDEX idx_inc_corr     (correlation_id),
    INDEX idx_inc_service  (affected_service)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS metrics (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    metric_type  ENUM('CPU_UTILIZATION','MEMORY_UTILIZATION','ERROR_RATE',
                      'LATENCY_P50','LATENCY_P95','LATENCY_P99',
                      'REQUEST_COUNT','ERROR_COUNT','AVAILABILITY') NOT NULL,
    value        DOUBLE NOT NULL,
    unit         VARCHAR(30),
    recorded_at  DATETIME(6) NOT NULL,
    source       VARCHAR(50) DEFAULT 'CLOUDWATCH',
    created_at   DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    INDEX idx_met_svc_time (service_name, recorded_at),
    INDEX idx_met_type     (metric_type),
    INDEX idx_met_recorded (recorded_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS alerts (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    message         TEXT NOT NULL,
    severity        ENUM('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL,
    status          ENUM('FIRING','RESOLVED','SILENCED') NOT NULL DEFAULT 'FIRING',
    threshold_value DOUBLE,
    actual_value    DOUBLE,
    metric_name     VARCHAR(100),
    service_name    VARCHAR(100),
    incident_id     BIGINT,
    triggered_at    DATETIME(6) NOT NULL,
    resolved_at     DATETIME(6),
    created_at      DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT fk_alert_incident FOREIGN KEY (incident_id) REFERENCES incidents(id) ON DELETE SET NULL,
    INDEX idx_alert_incident (incident_id),
    INDEX idx_alert_status   (status),
    INDEX idx_alert_time     (triggered_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS reports (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    title          VARCHAR(255) NOT NULL,
    report_type    ENUM('INCIDENT_SUMMARY','DEPLOYMENT_SAFETY','METRICS_OVERVIEW','DAILY_DIGEST') NOT NULL,
    status         ENUM('PENDING','GENERATING','COMPLETED','FAILED') NOT NULL DEFAULT 'PENDING',
    s3_key         VARCHAR(512),
    s3_url         VARCHAR(1024),
    file_size_bytes BIGINT,
    period_start   DATETIME(6),
    period_end     DATETIME(6),
    incident_count INT,
    alert_count    INT,
    summary        TEXT,
    generated_at   DATETIME(6),
    generated_by   BIGINT,
    created_at     DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT fk_report_user FOREIGN KEY (generated_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_rep_type   (report_type),
    INDEX idx_rep_status (status),
    INDEX idx_rep_time   (generated_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
