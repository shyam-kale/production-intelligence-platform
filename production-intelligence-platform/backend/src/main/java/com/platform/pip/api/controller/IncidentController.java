package com.platform.pip.api.controller;

import com.platform.pip.application.service.IncidentService;
import com.platform.pip.domain.model.Incident;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;

@RestController
@RequestMapping("/api/v1/incidents")
@RequiredArgsConstructor
public class IncidentController {

    private final IncidentService incidentService;

    @GetMapping
    public ResponseEntity<Page<Incident>> list(
        @RequestParam(required = false) Incident.IncidentStatus status,
        @RequestParam(required = false) Incident.Severity severity,
        @RequestParam(required = false) Incident.IncidentType type,
        @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant from,
        @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant to,
        @RequestParam(required = false) String service,
        @PageableDefault(size = 20, sort = "detectedAt") Pageable pageable
    ) {
        return ResponseEntity.ok(
            incidentService.list(status, severity, type, from, to, service, pageable));
    }

    @GetMapping("/{uuid}")
    public ResponseEntity<Incident> getByUuid(@PathVariable String uuid) {
        return ResponseEntity.ok(incidentService.getByUuid(uuid));
    }

    @PostMapping("/{uuid}/acknowledge")
    @PreAuthorize("hasAnyRole('ADMIN','OPERATOR')")
    public ResponseEntity<Incident> acknowledge(@PathVariable String uuid) {
        return ResponseEntity.ok(incidentService.acknowledge(uuid));
    }

    @PostMapping("/{uuid}/resolve")
    @PreAuthorize("hasAnyRole('ADMIN','OPERATOR')")
    public ResponseEntity<Incident> resolve(
        @PathVariable String uuid,
        @Valid @RequestBody ResolveRequest req
    ) {
        return ResponseEntity.ok(incidentService.resolve(uuid, req.notes()));
    }

    @GetMapping("/stats")
    public ResponseEntity<IncidentService.DashboardStats> stats() {
        return ResponseEntity.ok(incidentService.getDashboardStats());
    }

    public record ResolveRequest(@NotBlank String notes) {}
}
