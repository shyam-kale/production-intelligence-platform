package com.platform.pip.infrastructure.aws;

import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import io.github.resilience4j.retry.annotation.Retry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.*;

import java.nio.charset.StandardCharsets;
import java.time.Instant;

@Service
@RequiredArgsConstructor
@Slf4j
public class S3Service {

    private final S3Client s3;

    @Value("${aws.s3.bucket}")         private String bucket;
    @Value("${aws.s3.reports-prefix}") private String prefix;
    @Value("${aws.region}")            private String region;

    @CircuitBreaker(name = "s3", fallbackMethod = "uploadFallback")
    @Retry(name = "s3")
    public UploadResult upload(String content, String filename) {
        String key = prefix + Instant.now().toString().substring(0, 10) + "/" + filename;
        byte[] bytes = content.getBytes(StandardCharsets.UTF_8);

        s3.putObject(
            PutObjectRequest.builder()
                .bucket(bucket).key(key)
                .contentType("application/json")
                .serverSideEncryption(ServerSideEncryption.AES256)
                .build(),
            RequestBody.fromBytes(bytes));

        String url = "https://%s.s3.%s.amazonaws.com/%s".formatted(bucket, region, key);
        log.info("Report uploaded: {}", url);
        return new UploadResult(key, url, bytes.length);
    }

    public UploadResult uploadFallback(String content, String filename, Exception ex) {
        throw new RuntimeException("S3 unavailable: " + ex.getMessage(), ex);
    }

    public record UploadResult(String key, String url, long sizeBytes) {}
}
