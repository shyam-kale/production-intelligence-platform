package com.platform.pip.infrastructure.aws;

import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import io.github.resilience4j.retry.annotation.Retry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.services.cloudwatch.CloudWatchClient;
import software.amazon.awssdk.services.cloudwatch.model.*;
import software.amazon.awssdk.services.cloudwatchlogs.CloudWatchLogsClient;
import software.amazon.awssdk.services.cloudwatchlogs.model.*;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Collections;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class CloudWatchService {

    private final CloudWatchClient cwClient;
    private final CloudWatchLogsClient cwLogsClient;

    @Value("${aws.cloudwatch.metrics-namespace}") private String namespace;
    @Value("${aws.cloudwatch.log-group}")          private String logGroup;
    @Value("${aws.cloudwatch.lookback-minutes}")   private int    lookback;

    @CircuitBreaker(name = "cloudwatch", fallbackMethod = "healthFallback")
    @Retry(name = "cloudwatch")
    public SystemHealth fetchHealth(String service) {
        Instant end = Instant.now();
        Instant start = end.minus(lookback, ChronoUnit.MINUTES);

        List<MetricDataQuery> queries = List.of(
            query("cpu", "CPUUtilization",    service, "Average"),
            query("mem", "MemoryUtilization", service, "Average"),
            query("err", "ErrorRate",         service, "Sum"),
            query("lat", "Latency",           service, "p99")
        );

        GetMetricDataResponse resp = cwClient.getMetricData(
            GetMetricDataRequest.builder()
                .startTime(start).endTime(end)
                .metricDataQueries(queries)
                .build());

        double cpu = 0, mem = 0, err = 0, lat = 0;
        for (MetricDataResult r : resp.metricDataResults()) {
            if (r.values().isEmpty()) continue;
            double v = r.values().get(0);
            switch (r.id()) {
                case "cpu" -> cpu = v;
                case "mem" -> mem = v;
                case "err" -> err = v;
                case "lat" -> lat = v;
            }
        }
        return new SystemHealth(cpu, mem, err, (long) lat, true);
    }

    @CircuitBreaker(name = "cloudwatch", fallbackMethod = "logsFallback")
    @Retry(name = "cloudwatch")
    public List<FilteredLogEvent> fetchLogs(String pattern, int limit) {
        Instant start = Instant.now().minus(lookback, ChronoUnit.MINUTES);
        FilterLogEventsResponse resp = cwLogsClient.filterLogEvents(
            FilterLogEventsRequest.builder()
                .logGroupName(logGroup)
                .filterPattern(pattern)
                .startTime(start.toEpochMilli())
                .limit(limit)
                .build());
        return resp.events();
    }

    // ---- Fallbacks ----

    public SystemHealth healthFallback(String service, Exception ex) {
        log.warn("CloudWatch CB open for {}: {}", service, ex.getMessage());
        return new SystemHealth(0, 0, 0, 0, false);
    }

    public List<FilteredLogEvent> logsFallback(String pattern, int limit, Exception ex) {
        log.warn("CloudWatch logs CB open: {}", ex.getMessage());
        return Collections.emptyList();
    }

    // ---- Helpers ----

    private MetricDataQuery query(String id, String name, String service, String stat) {
        return MetricDataQuery.builder()
            .id(id)
            .metricStat(MetricStat.builder()
                .metric(Metric.builder()
                    .namespace(namespace)
                    .metricName(name)
                    .dimensions(Dimension.builder()
                        .name("ServiceName").value(service).build())
                    .build())
                .period(300)
                .stat(stat)
                .build())
            .returnData(true)
            .build();
    }

    public record SystemHealth(
        double cpu,
        double memory,
        double errorRate,
        long latencyP99Ms,
        boolean available
    ) {}
}
