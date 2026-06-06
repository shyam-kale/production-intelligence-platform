package com.platform.pip.application.service;

import com.platform.pip.domain.model.Alert;
import com.platform.pip.domain.model.Incident;
import com.platform.pip.domain.repository.AlertRepository;
import com.platform.pip.domain.repository.IncidentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.NoSuchElementException;

@Service
@RequiredArgsConstructor
@Slf4j
public class IncidentService {

    private final IncidentRepository incidentRepository;
    private final AlertRepository    alertRepository;

    @Cacheable(value = "incidents", key = "#uuid")
    public Incident getByUuid(String uuid) {
        return incidentRepository.findByIncidentUuid(uuid)
            .orElseThrow(() -> new NoSuchElementException("Incident not found: " + uuid));
    }

    public Page<Incident> list(Incident.IncidentStatus status, Incident.Severity severity,
                                Incident.IncidentType type, Instant from, Instant to,
                                String service, Pageable pageable) {
        return incidentRepository.findWithFilters(status, severity, type, from, to, service, pageable);
    }

    @Transactional
    @CacheEvict(value = "incidents", key = "#uuid")
    public Incident resolve(String uuid, String notes) {
        Incident inc = getByUuid(uuid);
        inc.resolve(notes);
        alertRepository.findByIncidentId(inc.getId()).forEach(Alert::resolve);
        return incidentRepository.save(inc);
    }

    @Transactional
    @CacheEvict(value = "incidents", key = "#uuid")
    public Incident acknowledge(String uuid) {
        Incident inc = getByUuid(uuid);
        inc.acknowledge();
        return incidentRepository.save(inc);
    }

    public DashboardStats getDashboardStats() {
        return new DashboardStats(
            incidentRepository.countActiveIncidents(),
            incidentRepository.countCriticalActive(),
            alertRepository.countFiring()
        );
    }

    public record DashboardStats(long activeIncidents, long criticalIncidents, long firingAlerts) {}
}
