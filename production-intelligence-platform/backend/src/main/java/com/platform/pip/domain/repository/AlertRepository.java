package com.platform.pip.domain.repository;

import com.platform.pip.domain.model.Alert;
import com.platform.pip.domain.model.Incident;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;

@Repository
public interface AlertRepository extends JpaRepository<Alert, Long> {

    Page<Alert> findByStatus(Alert.AlertStatus status, Pageable pageable);

    List<Alert> findByIncidentId(Long incidentId);

    @Query("""
        SELECT a FROM Alert a
        WHERE (:status   IS NULL OR a.status      = :status)
          AND (:severity IS NULL OR a.severity    = :severity)
          AND (:from     IS NULL OR a.triggeredAt >= :from)
          AND (:to       IS NULL OR a.triggeredAt <= :to)
        ORDER BY a.triggeredAt DESC
        """)
    Page<Alert> findWithFilters(
        @Param("status")   Alert.AlertStatus status,
        @Param("severity") Incident.Severity severity,
        @Param("from")     Instant from,
        @Param("to")       Instant to,
        Pageable pageable
    );

    @Query("SELECT COUNT(a) FROM Alert a WHERE a.status = 'FIRING'")
    long countFiring();
}
