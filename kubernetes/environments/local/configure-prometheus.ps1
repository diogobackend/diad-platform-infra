$ErrorActionPreference = "Stop"

$OutputEncoding = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$source = Join-Path $PSScriptRoot "../../../observability/prometheus/prometheus.yml"
$rulesSource = Join-Path $PSScriptRoot "../../../observability/prometheus/rules"

$config = Get-Content -LiteralPath $source -Raw -Encoding UTF8

$config = $config.Replace(
    "postgres-exporter:9187",
    "postgres-exporter.diad-data.svc.cluster.local:9187"
).Replace(
    "redis-exporter:9121",
    "redis-exporter.diad-data.svc.cluster.local:9121"
).Replace(
    "kafka-exporter:9308",
    "kafka-exporter.diad-messaging.svc.cluster.local:9308"
).Replace(
    "rabbitmq:15692",
    "rabbitmq.diad-messaging.svc.cluster.local:15692"
)

$config = $config.Replace(
    '  - "/etc/prometheus/rules/redis-alerts.yml"',
    ('  - "/etc/prometheus/rules/redis-alerts.yml"' + "`n" +
     '  - "/etc/prometheus/rules/kubernetes-alerts.yml"')
)

$config = $config.TrimEnd() + "`n`n" + @'
  - job_name: kube-state-metrics
    metrics_path: /metrics
    static_configs:
      - targets: ["kube-state-metrics.diad-observability.svc.cluster.local:8080"]

  - job_name: kube-state-metrics-telemetry
    metrics_path: /metrics
    static_configs:
      - targets: ["kube-state-metrics.diad-observability.svc.cluster.local:8081"]

  - job_name: kubernetes-cadvisor
    scheme: https
    kubernetes_sd_configs:
      - role: node

    authorization:
      type: Bearer
      credentials_file: /var/run/secrets/kubernetes.io/serviceaccount/token

    tls_config:
      ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt

    relabel_configs:
      - source_labels: [__meta_kubernetes_node_name]
        target_label: node

      - target_label: __address__
        replacement: kubernetes.default.svc:443

      - source_labels: [__meta_kubernetes_node_name]
        regex: (.+)
        target_label: __metrics_path__
        replacement: /api/v1/nodes/${1}/proxy/metrics/cadvisor

    metric_relabel_configs:
      - source_labels: [__name__]
        regex: 'container_cpu_.*|container_memory_.*|container_fs_.*|container_network_.*|container_spec_.*|container_start_time_seconds|container_last_seen'
        action: keep
'@ + "`n"

$tempFile = New-TemporaryFile

try {
    [System.IO.File]::WriteAllText(
        $tempFile.FullName,
        $config,
        [System.Text.UTF8Encoding]::new($false)
    )

    kubectl --context docker-desktop create configmap prometheus-config `
        -n diad-observability `
        --from-file="prometheus.yml=$($tempFile.FullName)" `
        --dry-run=client -o yaml |
        kubectl --context docker-desktop apply -f -

    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao atualizar o ConfigMap prometheus-config."
    }
} finally {
    Remove-Item $tempFile.FullName -Force
}

kubectl --context docker-desktop create configmap prometheus-rules `
    -n diad-observability `
    --from-file="$rulesSource" `
    --dry-run=client -o yaml |
    kubectl --context docker-desktop apply -f -

if ($LASTEXITCODE -ne 0) {
    throw "Falha ao atualizar o ConfigMap prometheus-rules."
}