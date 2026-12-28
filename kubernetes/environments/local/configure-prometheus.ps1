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

$config = $config.TrimEnd() + "`n`n" + @"
  - job_name: kube-state-metrics
    metrics_path: /metrics
    static_configs:
      - targets: ["kube-state-metrics.diad-observability.svc.cluster.local:8080"]

  - job_name: kube-state-metrics-telemetry
    metrics_path: /metrics
    static_configs:
      - targets: ["kube-state-metrics.diad-observability.svc.cluster.local:8081"]
"@ + "`n"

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