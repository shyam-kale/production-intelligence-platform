package com.platform.pip.application.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.platform.pip.domain.model.Report;
import com.platform.pip.domain.model.User;
import com.platform.pip.domain.repository.AlertRepository;
import com.platform.pip.domain.repository.IncidentRepository;
import com.platform.pip.domain.repository.ReportRepository;
import com.platform.pip.infrastructure.aws.S3Service;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class ReportService {

    private final ReportRepository   reportRepository;
    private final IncidentRepository incidentRepository;
    private final AlertRepository    alertRepository;
    private final S3Service          s3Service;
    private final ObjectMapper       objectMapper;

    @Transactional
    @Async
    public Report generateIncidentReport(Instant from, Instant to, User requestedBy) {
        Report report = reportRepository.save(Report.builder()
            .title("Incident Summary " + from.toString().substring(0, 10))
            .reportType(Report.ReportType.INCIDENT_SUMMARY)
            .status(Report.ReportStatus.GENERATING)
            .periodStart(from).periodEnd(to)
            .generatedBy(requestedBy)
            .build());

        try {
            long incCount   = incidentRepository.count();
            long alertCount = alertRepository.count();

            Map<String, Object> payload = Map.of(
                "reportId",      report.getId(),
                "period",        Map.of("from", from.toString(), "to", to.toString()),
                "incidentCount", incCount,
                "alertCount",    alertCount,
                "generatedAt",   Instant.now().toString()
            );

            String json = objectMapper.writerWithDefaultPrettyPrinter().writeValueAsString(payload);
            S3Service.UploadResult upload = s3Service.upload(json,
                "incident-report-" + report.getId() + ".json");

            report.markCompleted(upload.key(), upload.url(), upload.sizeBytes());
            report.setIncidentCount((int) incCount);
            report.setAlertCount((int) alertCount);
            report.setSummary("Report covers %d incidents and %d alerts.".formatted(incCount, alertCount));
        } catch (Exception e) {
            report.markFailed();
            log.error("Report generation failed for id={}: {}", report.getId(), e.getMessage(), e);
        }
        return reportRepository.save(report);
    }

    public Page<Report> list(Pageable pageable) {
        return reportRepository.findAll(pageable);
    }

    public Report getById(Long id) {
        return reportRepository.findById(id)
            .orElseThrow(() -> new java.util.NoSuchElementException("Report not found: " + id));
    }
}
