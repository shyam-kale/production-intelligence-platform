package com.platform.pip.domain.repository;

import com.platform.pip.domain.model.MetricSnapshot;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface MetricRepository extends JpaRepository<MetricSnapshot, Long> {

    List<MetricSnapshot> findByServiceNameAndMetricTypeAndRecordedAtBetween(
        String serviceName, MetricSnapshot.MetricType type, Instant from, Instant to);

    @Query("SELECT AVG(m.value) FROM MetricSnapshot m WHERE m.serviceName = :s AND m.metricType = :t AND m.recordedAt >= :since")
    Optional<Double> avgValue(@Param("s") String service,
                               @Param("t") MetricSnapshot.MetricType type,
                               @Param("since") Instant since);

    @Query("SELECT MAX(m.value) FROM MetricSnapshot m WHERE m.serviceName = :s AND m.metricType = :t AND m.recordedAt >= :since")
    Optional<Double> maxValue(@Param("s") String service,
                               @Param("t") MetricSnapshot.MetricType type,
                               @Param("since") Instant since);
}
