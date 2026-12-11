FROM busybox:1.37.0-musl AS healthcheck

FROM otel/opentelemetry-collector-contrib:0.144.0

COPY --from=healthcheck /bin/busybox /bin/busybox