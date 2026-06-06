package com.platform.pip.domain.repository;

import com.platform.pip.domain.model.Incident;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface IncidentRepository extends JpaRepository<Incident, Long> {

    Optional<Incident> findByIncidentUuid(String uuid);

    @Query("""
        SELECT i FROM Incident i
        WHERE (:status   IS NULL OR i.status          = :status)
          AND (:severity IS NULL OR i.severity        = :severity)
          AND (:type     IS NULL OR i.type            = :type)
          AND (:from     IS NULL OR i.detectedAt     >= :from)
          AND (:to       IS NULL OR i.detectedAt     <= :to)
          AND (:service  IS NULL OR i.affectedService = :service)
        ORDER BY i.detectedAt DESC
        """)
    Page<Incident> findWithFilters(
        @Param("status")   Incident.IncidentStatus status,
        @Param("severity") Incident.Severity severity,
        @Param("type")     Incident.IncidentType type,
        @Param("from")     Instant from,
        @Param("to")       Instant to,
        @Param("service")  String service,
        Pageable pageable
    );

    @Query("SELECT COUNT(i) FROM Incident i WHERE i.status IN ('OPEN','ACKNOWLEDGED')")
    long countActiveIncidents();

    @Query("SELECT COUNT(i) FROM Incident i WHERE i.severity = 'CRITICAL' AND i.status IN ('OPEN','ACKNOWLEDGED')")
    long countCriticalActive();

    boolean existsByCorrelationIdAndStatusIn(String correlationId, List<Incident.IncidentStatus> statuses);
}
