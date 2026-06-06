package com.platform.pip.domain.repository;

import com.platform.pip.domain.model.Report;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ReportRepository extends JpaRepository<Report, Long> {
    Page<Report> findByReportType(Report.ReportType type, Pageable pageable);
    Page<Report> findByStatus(Report.ReportStatus status, Pageable pageable);
}
