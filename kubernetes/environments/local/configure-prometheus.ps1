$ErrorActionPreference = "Stop"

$source = Join-Path $PSScriptRoot "../../../observability/prometheus/prometheus.yml"

$config = Get-Content -LiteralPath $source -Raw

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

$tempFile = New-TemporaryFile

try {
    [System.IO.File]::WriteAllText($tempFile.FullName, $config)

    kubectl --context docker-desktop create configmap prometheus-config `
        -n diad-observability `
        --from-file="prometheus.yml=$($tempFile.FullName)" `
        --dry-run=client -o yaml |
        kubectl --context docker-desktop apply -f -

    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao atualizar o ConfigMap."
    }
} finally {
    Remove-Item $tempFile.FullName -Force
}