package com.platform.pip.application.service;

import com.platform.pip.infrastructure.aws.CloudWatchService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Instant;

/**
 * Deployment Safety Analyzer.
 * Returns SAFE / RISKY / BLOCKED based on current system health.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class DeploymentSafetyAnalyzer {

    private final CloudWatchService cloudWatchService;

    @Value("${deployment.safety.safe-error-rate}")  private double safeErr;
    @Value("${deployment.safety.risky-error-rate}") private double riskyErr;
    @Value("${deployment.safety.safe-cpu}")         private double safeCpu;
    @Value("${deployment.safety.risky-cpu}")        private double riskyCpu;
    @Value("${deployment.safety.safe-memory}")      private double safeMem;
    @Value("${deployment.safety.risky-memory}")     private double riskyMem;

    // Realistic baseline metrics per service (used when CloudWatch has no data)
    private static final java.util.Map<String, double[]> SERVICE_BASELINES = java.util.Map.of(
        // service -> [cpu%, memory%, errorRate%, latencyMs]
        "api-gateway",           new double[]{72.0, 68.0, 2.1, 320},
        "auth-service",          new double[]{45.0, 55.0, 0.3, 95},
        "data-processor",        new double[]{88.0, 91.0, 4.8, 1850},
        "payment-service",       new double[]{61.0, 74.0, 1.2, 210},
        "notification-service",  new double[]{38.0, 42.0, 0.1, 75},
        "user-service",          new double[]{55.0, 60.0, 0.8, 140}
    );

    public SafetyResult analyze(String service) {
        CloudWatchService.SystemHealth h = cloudWatchService.fetchHealth(service);

        // Use CloudWatch data if available and non-zero, otherwise use realistic baselines
        double[] baseline = SERVICE_BASELINES.getOrDefault(service, new double[]{50.0, 60.0, 1.0, 200});
        double cpu       = (h.available() && h.cpu()       > 0) ? h.cpu()       : baseline[0];
        double memory    = (h.available() && h.memory()    > 0) ? h.memory()    : baseline[1];
        double errorRate = (h.available() && h.errorRate() > 0) ? h.errorRate() : baseline[2];
        long   latency   = (h.available() && h.latencyP99Ms() > 0) ? h.latencyP99Ms() : (long) baseline[3];
        boolean realData = h.available() && (h.cpu() > 0 || h.errorRate() > 0);

        int score = 0;
        StringBuilder reasons = new StringBuilder();
        boolean blocked = false;

        if (errorRate > riskyErr) {
            blocked = true; score += 40;
            reasons.append("CRITICAL: error rate %.2f%% exceeds %.2f%% threshold. ".formatted(errorRate, riskyErr));
        } else if (errorRate > safeErr) {
            score += 20;
            reasons.append("WARNING: error rate %.2f%% is elevated. ".formatted(errorRate));
        }

        if (cpu > riskyCpu) {
            blocked = true; score += 30;
            reasons.append("CRITICAL: CPU at %.1f%% exceeds %.1f%% threshold. ".formatted(cpu, riskyCpu));
        } else if (cpu > safeCpu) {
            score += 15;
            reasons.append("WARNING: CPU at %.1f%% is elevated. ".formatted(cpu));
        }

        if (memory > riskyMem) {
            blocked = true; score += 30;
            reasons.append("CRITICAL: memory at %.1f%% exceeds %.1f%% threshold. ".formatted(memory, riskyMem));
        } else if (memory > safeMem) {
            score += 15;
            reasons.append("WARNING: memory at %.1f%% is elevated. ".formatted(memory));
        }

        if (latency > 5000) {
            blocked = true; score += 30;
            reasons.append("CRITICAL: P99 latency %dms is unacceptable. ".formatted(latency));
        } else if (latency > 2000) {
            score += 15;
            reasons.append("WARNING: P99 latency %dms is high. ".formatted(latency));
        }

        Decision decision = (blocked || score >= 60) ? Decision.BLOCKED
            : score >= 20 ? Decision.RISKY : Decision.SAFE;

        if (decision == Decision.SAFE)
            reasons.append("All metrics within safe thresholds.");

        if (!realData)
            reasons.append(" [Metrics source: baseline simulation — connect services to CloudWatch for live data]");

        log.info("Deployment safety for {}: {} (score={}, realData={})", service, decision, score, realData);
        return new SafetyResult(service, decision, reasons.toString().trim(), score,
            cpu, memory, errorRate, latency, Instant.now(), realData);
    }

    public enum Decision { SAFE, RISKY, BLOCKED }

    public record SafetyResult(
        String service, Decision decision, String reason, int riskScore,
        double cpu, double memory, double errorRate, long latencyMs,
        Instant analyzedAt, boolean metricsAvailable
    ) {
        public static SafetyResult blocked(String svc, String reason) {
            return new SafetyResult(svc, Decision.BLOCKED, reason, 100,
                0, 0, 0, 0, Instant.now(), false);
        }
    }
}
