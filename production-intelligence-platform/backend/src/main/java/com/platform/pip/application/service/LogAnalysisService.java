package com.platform.pip.application.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.platform.pip.infrastructure.aws.CloudWatchService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.services.cloudwatchlogs.model.FilteredLogEvent;

import java.util.*;
import java.util.stream.Collectors;

/**
 * Log Analysis Service.
 * Parses structured JSON logs, traces by correlationId, identifies root causes.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class LogAnalysisService {

    private final CloudWatchService cloudWatchService;
    private final ObjectMapper objectMapper;

    public TraceResult traceByCorrelationId(String correlationId) {
        List<FilteredLogEvent> events = cloudWatchService.fetchLogs(
            "{ $.correlationId = \"%s\" }".formatted(correlationId), 500);

        List<LogEntry> entries = events.stream()
            .map(e -> parse(e.message(), e.timestamp()))
            .filter(Objects::nonNull)
            .sorted(Comparator.comparing(LogEntry::timestamp))
            .toList();

        String rootCause = entries.stream()
            .filter(e -> "ERROR".equals(e.level()) && e.exception() != null)
            .findFirst().map(LogEntry::exception)
            .orElseGet(() -> entries.stream()
                .filter(e -> "ERROR".equals(e.level()))
                .findFirst().map(LogEntry::message)
                .orElse("No root cause identified"));

        return new TraceResult(correlationId, entries.size(),
            (int) entries.stream().filter(e -> "ERROR".equals(e.level())).count(),
            entries, rootCause);
    }

    public ErrorSummary analyzeErrors() {
        List<FilteredLogEvent> events = cloudWatchService.fetchLogs("{ $.level = \"ERROR\" }", 200);
        Map<String, Long> freq = events.stream()
            .map(e -> parse(e.message(), e.timestamp()))
            .filter(Objects::nonNull)
            .collect(Collectors.groupingBy(e -> normalize(e.message()), Collectors.counting()));

        List<ErrorPattern> top = freq.entrySet().stream()
            .sorted(Map.Entry.<String, Long>comparingByValue().reversed())
            .limit(10)
            .map(en -> new ErrorPattern(en.getKey(), en.getValue()))
            .toList();

        return new ErrorSummary(events.size(), top,
            top.isEmpty() ? "No errors" : top.get(0).pattern());
    }

    private LogEntry parse(String msg, Long ts) {
        try {
            if (msg != null && msg.trim().startsWith("{")) {
                JsonNode n = objectMapper.readTree(msg);
                return new LogEntry(ts, text(n, "level", "INFO"), text(n, "message", msg),
                    text(n, "correlationId", null), text(n, "exception", null));
            }
            String lvl = msg != null && msg.matches("(?i).*(error|exception|failed).*") ? "ERROR" : "INFO";
            return new LogEntry(ts, lvl, msg, null, null);
        } catch (Exception e) { return null; }
    }

    private String text(JsonNode n, String f, String def) {
        JsonNode v = n.get(f);
        return (v != null && !v.isNull()) ? v.asText() : def;
    }

    private String normalize(String msg) {
        if (msg == null) return "unknown";
        return msg
            .replaceAll("[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}", "<UUID>")
            .replaceAll("\\d+", "<N>")
            .substring(0, Math.min(80, msg.length()));
    }

    public record LogEntry(Long timestamp, String level, String message,
                            String correlationId, String exception) {}
    public record ErrorPattern(String pattern, long count) {}
    public record TraceResult(String correlationId, int total, int errors,
                               List<LogEntry> entries, String rootCause) {}
    public record ErrorSummary(int totalErrors, List<ErrorPattern> topPatterns, String rootCause) {}
}
