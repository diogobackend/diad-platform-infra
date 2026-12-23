# DIAD Platform Infra

Infraestrutura compartilhada da **Dia D Simulation Platform**, responsável por disponibilizar, configurar e monitorar os componentes técnicos utilizados pelos microsserviços, desde o desenvolvimento local até a futura implantação em ambientes gerenciados.

- [Documentação da plataforma](https://github.com/diogobackend/diad-simulation-platform)
- [Repositório de infraestrutura](https://github.com/diogobackend/diad-platform-infra)

**Atualização:** 23/12/2026 — infraestrutura local concluída; etapa 268 (Kubernetes) iniciada, ainda sem cluster configurado.

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Objetivos e princípios](#2-objetivos-e-princípios)
3. [Responsabilidades e limites](#3-responsabilidades-e-limites)
4. [Arquitetura atual](#4-arquitetura-atual)
5. [Arquitetura alvo e ambientes](#5-arquitetura-alvo-e-ambientes)
6. [Stack técnica](#6-stack-técnica)
7. [Estrutura do repositório](#7-estrutura-do-repositório)
8. [Observabilidade integrada](#8-observabilidade-integrada)
9. [OpenTelemetry Collector](#9-opentelemetry-collector)
10. [Prometheus](#10-prometheus)
11. [Grafana](#11-grafana)
12. [Loki](#12-loki)
13. [Tempo](#13-tempo)
14. [Alertmanager e notificações](#14-alertmanager-e-notificações)
15. [Integração com microsserviços e Starter](#15-integração-com-microsserviços-e-starter)
16. [PostgreSQL](#16-postgresql)
17. [Kafka](#17-kafka)
18. [RabbitMQ](#18-rabbitmq)
19. [Redis](#19-redis)
20. [Docker Compose](#20-docker-compose)
21. [Redes e portas](#21-redes-e-portas)
22. [Execução local e comandos](#22-execução-local-e-comandos)
23. [Kubernetes](#23-kubernetes)
24. [Helm](#24-helm)
25. [Terraform e Infrastructure as Code](#25-terraform-e-infrastructure-as-code)
26. [Segurança e governança](#26-segurança-e-governança)
27. [Persistência e recuperação](#27-persistência-e-recuperação)
28. [Escalabilidade e confiabilidade](#28-escalabilidade-e-confiabilidade)
29. [CI/CD](#29-cicd)
30. [Estratégia de validação](#30-estratégia-de-validação)
31. [Roadmap de desenvolvimento](#31-roadmap-de-desenvolvimento)
32. [Status atual](#32-status-atual)
33. [Repositórios relacionados](#33-repositórios-relacionados)

---

## 1. Visão geral

O `diad-platform-infra` centraliza a infraestrutura da plataforma, evitando que cada aplicação precise provisionar e administrar individualmente serviços compartilhados.

A implementação local já disponibiliza observabilidade centralizada (métricas, logs e traces), alertas operacionais, banco de dados relacional, mensageria por eventos e filas e cache em memória. A próxima evolução é reproduzir essa arquitetura em Kubernetes e desenvolver automação declarativa para implantação e provisionamento com Helm e Terraform.

Este repositório não é um microsserviço de negócio, não contém uma aplicação Spring Boot própria e não substitui os repositórios das aplicações.

Os termos **implementado**, **validado localmente** e **planejado** são distintos. O funcionamento de containers locais não comprova, por si só, alta disponibilidade, capacidade produtiva ou execução em nuvem.

## 2. Objetivos e princípios

- Padronizar ambientes e reduzir a complexidade de integração dos microsserviços.
- Tornar infraestrutura, configurações e dashboards reproduzíveis e versionáveis.
- Correlacionar telemetria para diagnosticar falhas, latência e dependências.
- Detectar incidentes e comunicar sua abertura e recuperação.
- Disponibilizar serviços de dados, cache e mensageria com isolamento lógico entre aplicações.
- Promover segurança por padrão, menor privilégio e gestão externa de credenciais.
- Automatizar validações, provisionamento, implantação e recuperação.
- Permitir evolução gradual de capacidade, disponibilidade e segurança sem acoplar regras de negócio à infraestrutura.
- Controlar custos, cardinalidade, retenção e consumo de recursos conforme os requisitos de cada ambiente.

## 3. Responsabilidades e limites

| Camada | Responsabilidade |
|---|---|
| Infraestrutura local | Docker Compose, redes, volumes, configurações dos serviços e testes operacionais |
| Observabilidade | Coleta, armazenamento, consulta, correlação, dashboards e alertas |
| Dados | PostgreSQL e Redis; configuração e operação da infraestrutura |
| Mensageria | Kafka e RabbitMQ; disponibilidade dos brokers, recursos compartilhados e monitoramento |
| Orquestração (planejada) | Kubernetes, configuração de workloads, serviços internos, volumes e políticas |
| Empacotamento (planejado) | Helm, charts, valores por ambiente e gestão de releases |
| Provisionamento (planejado) | Terraform, recursos do provedor, redes, identidade, armazenamento, cluster e serviços gerenciados |
| Automação (planejada) | GitHub Actions, controles de qualidade, segurança e implantação |

Fora do escopo: regras de negócio, autenticação funcional de usuários, API Gateway, Config Server, entidades de domínio compartilhadas indiscriminadamente, workflows de negócio e processamento de eventos de domínio. A infraestrutura oferece mecanismos técnicos; cada aplicação implementa seus próprios contratos, migrations, produtores, consumidores, cache e requisitos de consistência.

## 4. Arquitetura atual

A arquitetura abaixo representa os fluxos principais já configurados no Docker Compose.

```mermaid
flowchart LR
    APP[Microsserviços instrumentados] -->|OTLP| OTEL[OpenTelemetry Collector]
    OTEL -->|Métricas via exporter| PM[Prometheus]
    OTEL -->|Logs OTLP HTTP| LK[Loki]
    OTEL -->|Traces OTLP gRPC| TP[Tempo]
    TP -->|Span metrics e exemplars por remote write| PM
    PM -->|Avaliação de regras| AM[Alertmanager]
    AM -->|Alertas e resoluções| TG[Telegram]
    GF[Grafana] --> PM
    GF --> LK
    GF --> TP
    GF --> AM
    APP --> PG[PostgreSQL]
    APP -. Integrações conforme demanda .-> KF[Kafka]
    APP -. Integrações conforme demanda .-> RM[RabbitMQ]
    APP -. Integrações conforme demanda .-> RD[Redis]
    PM -->|Scrape| KE[Kafka Exporter]
    KE --> KF
    PM -->|Scrape nativo| RM
    PM -->|Scrape| PE[PostgreSQL Exporter]
    PE --> PG
    PM -->|Scrape| RE[Redis Exporter]
    RE --> RD
    UI[Kafka UI] --> KF
```

No fluxo de métricas das aplicações, o Collector expõe as séries em uma porta interna para coleta do Prometheus. O Tempo complementa as métricas com métricas derivadas de spans e exemplars; não se trata de configurar uma segunda coleta idêntica dos mesmos indicadores.

O Auth Service é a referência de integração da plataforma. Os demais serviços serão conectados conforme forem desenvolvidos; a existência dos brokers e do Redis não significa que já existam consumidores ou caches de negócio em produção.

## 5. Arquitetura alvo e ambientes

A arquitetura futura preservará os contratos de integração e separará a criação de infraestrutura da implantação das aplicações.

```mermaid
flowchart TB
    GIT[Git e revisão de código] --> CI[GitHub Actions]
    CI -->|Plan e apply controlados| TF[Terraform]
    TF --> NET[Redes, identidade e segurança]
    TF --> K8S[Cluster Kubernetes]
    TF --> MAN[Serviços gerenciados, quando adotados]
    CI -->|Validação e releases| HL[Helm]
    HL --> K8S
    K8S --> OBS[Workloads de observabilidade]
    K8S --> APPS[Microsserviços]
    K8S --> SELF[Serviços de dados autogerenciados, quando adotados]
    APPS --> MAN
    APPS --> SELF
    APPS --> OBS
```

| Ambiente | Estratégia |
|---|---|
| Local – Compose | Implementado: execução integrada, persistência local e diagnóstico |
| Local – Kubernetes | Em início: cluster Docker Desktop, experimentação e validação dos manifests |
| DEV | Planejado: ambiente isolado, integração contínua e validação de novos componentes |
| QA | Planejado: testes integrados, de regressão, carga e recuperação |
| PROD | Planejado: ambiente segregado, controles de acesso, redundância, backups, SLOs e aprovações |

A definição de AWS, Azure, GCP ou outra infraestrutura ainda está em aberto. Não há compromisso com EKS, RDS, MSK, ElastiCache ou equivalentes até que o provedor e os requisitos sejam escolhidos.

A produção poderá combinar serviços gerenciados para bancos e brokers com workloads Kubernetes. Não será obrigatório executar todos os componentes como StatefulSets. A decisão deverá considerar custo, compatibilidade, disponibilidade, operação, segurança e recuperação.

## 6. Stack técnica

### Versões verificadas na configuração local

| Componente | Imagem/versão |
|---|---|
| OpenTelemetry Collector Contrib | 0.144.0; imagem customizada `diad-otel-collector:0.144.0` |
| Prometheus | `prom/prometheus:v3.5.0` |
| Grafana | `grafana/grafana:12.4.0` |
| Loki | `grafana/loki:3.5.0` |
| Tempo | `grafana/tempo:2.9.1` |
| Alertmanager | `prom/alertmanager:v0.28.1` |
| PostgreSQL | `postgres:17` |
| PostgreSQL Exporter | `prometheuscommunity/postgres-exporter:v0.21.1` |
| Apache Kafka | `apache/kafka:4.1.1` |
| Kafka UI (Kafbat) | `ghcr.io/kafbat/kafka-ui:v1.5.0` |
| Kafka Exporter | `danielqsj/kafka-exporter:v1.12.0` |
| RabbitMQ | `rabbitmq:4.4.2-management` |
| RabbitMQ Init | `curlimages/curl:8.17.0` |
| Redis | `redis:8.12.2-alpine` |
| Redis Exporter | `oliver006/redis_exporter:v1.99.0-alpine` |

As versões acima representam a configuração verificada, não uma afirmação de que sejam as mais recentes. A imagem PostgreSQL fixa a versão principal, não o patch; a fixação por patch/digest e atualização controlada serão avaliadas na consolidação.

### Ferramentas e tecnologias em evolução

| Tecnologia | Finalidade | Status |
|---|---|---|
| Docker / Docker Compose | Execução local integrada | Operacional |
| kubectl | Administração declarativa do Kubernetes | Cliente v1.36.1 identificado |
| Kustomize | Composição de manifests durante desenvolvimento, se necessário | Cliente v5.8.1 identificado |
| Kubernetes / kind | Cluster e orquestração local | Cluster ainda não configurado |
| Helm | Empacotamento e releases | Planejado |
| Terraform / HCL | Provisionamento e gestão de recursos | Planejado |
| GitHub Actions | CI/CD | Planejado |
| YAML / JSON / SQL | Configurações, dashboards, definições e bootstrap | Utilizados |
| PromQL / LogQL / TraceQL | Consultas de telemetria | Disponíveis nos respectivos sistemas |

## 7. Estrutura do repositório

### Organização existente (recorte dos caminhos relevantes)

```text
diad-platform-infra/
├── .gitignore
├── README.md
├── docker-compose.yml
├── observability/
│   ├── otel-collector/
│   │   ├── Dockerfile
│   │   └── config.yml
│   ├── prometheus/
│   │   ├── prometheus.yml
│   │   └── rules/
│   │       ├── application-alerts.yml
│   │       ├── kafka-alerts.yml
│   │       ├── rabbitmq-alerts.yml
│   │       ├── postgres-alerts.yml
│   │       └── redis-alerts.yml
│   ├── grafana/
│   │   ├── dashboards/
│   │   └── provisioning/
│   ├── loki/config.yml
│   ├── tempo/config.yml
│   └── alertmanager/config.yml
├── databases/postgres/
│   ├── init/
│   ├── postgres.env.example
│   └── postgres-exporter.env.example
├── messaging/rabbitmq/
│   ├── enabled_plugins
│   ├── definitions.json
│   └── rabbitmq.env.example
└── cache/redis/
    ├── redis.conf
    ├── redis-users.acl.example
    ├── redis.env.example
    └── redis-exporter.env.example
```

Este recorte não é uma listagem exaustiva; arquivos de teste de regras e configurações adicionais permanecem em seus diretórios correspondentes.

Arquivos privados locais, não versionados: `secrets/`, `databases/postgres/postgres.env`, `docker-compose.override.yml` e arquivos de ambiente sensíveis.

### Organização proposta para as próximas etapas

```text
diad-platform-infra/
├── kubernetes/                 # etapa 268: manifests e validação inicial
│   ├── base/
│   └── environments/local/
├── helm/                       # etapa 269: empacotamento e releases
│   ├── charts/
│   └── environments/
│       ├── local/
│       ├── dev/
│       ├── qa/
│       └── prod/
├── terraform/                  # etapa 270: infraestrutura como código
│   ├── bootstrap/
│   ├── modules/
│   └── environments/
│       ├── dev/
│       ├── qa/
│       └── prod/
├── .github/workflows/           # etapa 271: CI/CD
├── scripts/
└── docs/
    ├── architecture/
    ├── runbooks/
    └── adr/
```

Os novos diretórios são uma proposta, não arquivos já existentes. Após a transição para Helm, cada recurso Kubernetes terá uma única fonte declarativa por ambiente; manifests iniciais não deverão disputar a gestão dos mesmos objetos com um release Helm. Configurações compartilhadas entre Compose e Kubernetes serão reutilizadas ou geradas de forma controlada, evitando cópias divergentes.

## 8. Observabilidade integrada

| Pilar | O que permite investigar | Armazenamento |
|---|---|---|
| Métricas | Volume de requisições, latência, erros, JVM, CPU, pool de conexões, disponibilidade e saturação | Prometheus |
| Logs | Exceções, eventos da aplicação, operações e contexto técnico | Loki |
| Traces | Caminho distribuído, duração dos spans, dependências e gargalos | Tempo |

A correlação utiliza identificadores como `traceId` e `spanId`, além da identificação de serviço e ambiente. O `correlationId` pode complementar o contexto quando propagado pela aplicação. Identificadores por requisição ou usuário não devem se tornar labels indexados de alta cardinalidade.

No Grafana, os dados permitem navegar entre sinais: logs e traces associados, indicadores de aplicação e infraestrutura e exemplars que apontam para traces representativos. A navegação por exemplar foi validada no Auth Service (login), com abertura do trace no Tempo. Nem toda métrica terá exemplar: sua existência depende da instrumentação, amostragem e janela consultada.

A arquitetura deve evitar duplicidade de telemetria e monitorar também a saúde dos próprios componentes de observabilidade.

## 9. OpenTelemetry Collector

Arquivo principal: `observability/otel-collector/config.yml`.

| Configuração | Valor atual |
|---|---|
| Receiver OTLP gRPC | 4317 |
| Receiver OTLP HTTP | 4318 |
| Processamento | batch |
| Health check interno | 13133 |
| Exporter Prometheus | 8889, na rede interna |
| Exporter de logs | `otlp_http/loki`, endpoint interno `http://loki:3100/otlp` |
| Exporter de traces | `otlp_grpc/tempo`, endpoint interno `tempo:4317` |
| Exporter adicional | debug, verbosity basic |

A imagem customizada possui os recursos necessários ao health check definido no Compose. O Collector não é o banco definitivo de telemetria: centraliza a recepção, o processamento e o encaminhamento aos backends.

Endpoints do host:

```text
http://localhost:4318/v1/traces
http://localhost:4318/v1/metrics
http://localhost:4318/v1/logs
localhost:4317 (OTLP gRPC)
```

Já foram validados a inicialização, o recebimento de métricas e traces do Auth Service e a integração dos pipelines com os backends. Na evolução para produção, avaliar controle de memória, filas de exportação, retry, TLS, autenticação, batch sizing e política de logs de debug.

## 10. Prometheus

Arquivo: `observability/prometheus/prometheus.yml`.

- Scrape e avaliação de regras: 15 segundos.
- Retenção configurada: 30 dias e 5 GB de TSDB, sem representar garantia de manter os 30 dias sob qualquer volume.
- Remote write receiver habilitado para métricas geradas pelo Tempo.
- Armazenamento de exemplars habilitado.
- Limites de amostras e labels configurados para controlar cardinalidade.
- Armazenamento local no volume `prometheus-data`.

### Jobs ativos

| Job | Destino interno |
|---|---|
| prometheus | localhost:9090 (no próprio container) |
| otel-collector | otel-collector:8889 |
| alertmanager | alertmanager:9093 |
| kafka-exporter | kafka-exporter:9308 |
| rabbitmq | rabbitmq:15692/metrics |
| rabbitmq-queues | rabbitmq:15692/metrics/detailed (vhost diad) |
| postgres-exporter | postgres-exporter:9187 |
| redis-exporter | redis-exporter:9121 |

Exemplos de consultas PromQL:

```promql
up
up{job="redis-exporter"}
redis_up{job="redis-exporter"}
100 * redis_memory_used_bytes / (redis_memory_max_bytes > 0)
sum(rate(redis_keyspace_hits_total[5m]))
```

Os testes de regras são mantidos próximos às configurações; por exemplo, `observability/prometheus/rules/redis-alerts.test.yml` contém cenários sintéticos de validação do Redis.

Os recursos das aplicações abrangem HTTP, JVM, CPU, disco e pools de conexão. Os nomes de séries variam com a instrumentação; consultar o Prometheus e os dashboards versionados para obter os nomes efetivamente disponíveis.

## 11. Grafana

Diretórios: `observability/grafana/dashboards/` e `observability/grafana/provisioning/`.

Fontes principais: Prometheus (métricas), Loki (logs) e Tempo (traces); acompanhamento de alertas integrado à observabilidade. Os dashboards são versionados em JSON e provisionados automaticamente, com a visão geral como página inicial configurada.

| Dashboard | UID | Painéis |
|---|---|---:|
| Observability Overview | diad-overview | 13 |
| HTTP Monitoring | diad-http | 7 |
| JVM Monitoring | diad-jvm | 5 |
| Application Resources | diad-resources | 9 |
| Database Monitoring (aplicação/pool) | diad-database | 9 |
| Alerts Monitoring | diad-alerts | 8 |
| Kafka Monitoring | diad-kafka | 16 |
| RabbitMQ Monitoring | diad-rabbitmq | 20 |
| PostgreSQL Monitoring | diad-postgres | 19 |
| Redis Monitoring | diad-redis | 22 |
| **Total** | **10 dashboards** | **128** |

O dashboard Database Monitoring investiga o uso da conexão pela aplicação; o PostgreSQL Monitoring investiga o servidor. Essa separação permite diferenciar saturação do pool de problemas do banco.

Os painéis representam métricas de disponibilidade, saúde, desempenho, tráfego, armazenamento, conexões e falhas. Dashboards de workflows distribuídos, filas de negócio e indicadores funcionais serão adicionados conforme as aplicações passarem a emitir tais métricas.

## 12. Loki

Arquivo: `observability/loki/config.yml`.

- Recebe logs OTLP encaminhados pelo Collector.
- Utiliza TSDB, schema v13 e armazenamento filesystem local.
- Retenção configurada em 720 horas (30 dias), com compactor habilitado.
- Metadados estruturados habilitados.
- Operação em instância única, sem autenticação própria no ambiente local.

Consulta ilustrativa (confirmar labels no Explore):

```logql
{service_name="diad-auth-service"}
{service_name="diad-auth-service"} |= "ERROR"
```

Identificadores de trace devem ser consultáveis como metadados ou conteúdo estruturado, sem criar uma série por requisição. A arquitetura de produção deverá prever autenticação na entrada, isolamento, armazenamento adequado e política de retenção conforme requisitos de privacidade e volume.

## 13. Tempo

Arquivo: `observability/tempo/config.yml`.

- Recebe spans via OTLP.
- Armazena traces localmente em `/var/tempo`, incluindo WAL e blocos.
- Retenção configurada em 720 horas (30 dias).
- Metrics generator com processadores `service-graphs` e `span-metrics`.
- Remote write para `http://prometheus:9090/api/v1/write`, com envio de exemplars.

Permite investigar dependências entre aplicações, duração dos spans e operações com falha, além de gerar métricas derivadas do tracing. A exportação de exemplars e a navegação Prometheus/Grafana → Tempo foram validadas.

A estratégia futura contempla object storage, dimensionamento, amostragem e retenção por ambiente.

## 14. Alertmanager e notificações

Arquivo: `observability/alertmanager/config.yml`.

O Prometheus avalia as regras; o Alertmanager agrupa, roteia, inibe e entrega notificações. O Telegram é o canal operacional validado no ambiente local.

| Parâmetro | Configuração |
|---|---|
| Agrupamento | alertname, application, severity |
| group_wait | 30s |
| group_interval | 5m |
| repeat_interval | 4h |
| resolve_timeout | 5m |
| send_resolved | true |

As mensagens apresentam severidade, aplicação, componente, descrição, horário, status e link para o dashboard relevante. Os links incluem contexto temporal: desde 15 minutos antes do início do alerta até o momento atual, ou até 5 minutos após a resolução. Quando disponíveis, labels e annotations direcionam filtros e painéis específicos.

### Regras carregadas (41)

| Arquivo | Regras |
|---|---:|
| application-alerts.yml | 10 |
| kafka-alerts.yml | 5 |
| rabbitmq-alerts.yml | 8 |
| postgres-alerts.yml | 7 |
| redis-alerts.yml | 11 |

**Aplicação e monitoramento:** HighHttpErrorRate, HighHttpLatency, HighJvmHeapMemoryUsage, HighCpuUsage, HighDiskUsage, HighConnectionPoolSaturation, DatabaseConnectionTimeout, PendingDatabaseConnections, MonitoringTargetDown e ApplicationTelemetryMissing.

**Kafka:** KafkaBrokerUnavailable, KafkaHighConsumerLag, KafkaCriticalConsumerLag, KafkaUnderReplicatedPartitions e KafkaPartitionWithoutLeader.

**RabbitMQ:** RabbitMQHighQueueBacklog, RabbitMQCriticalQueueBacklog, RabbitMQQueueWithoutConsumers, RabbitMQDeadLetterMessages, RabbitMQHighUnacknowledgedMessages, RabbitMQHighMemoryUsage, RabbitMQCriticalMemoryUsage e RabbitMQLowDiskSpace.

**PostgreSQL:** PostgreSQLUnavailable, PostgreSQLExporterScrapeError, PostgreSQLHighConnectionSaturation, PostgreSQLCriticalConnectionSaturation, PostgreSQLDeadlocks, PostgreSQLLongRunningTransaction e PostgreSQLLowCacheHitRatio.

**Redis:** RedisUnavailable, RedisExporterScrapeError, RedisHighMemoryUsage, RedisCriticalMemoryUsage, RedisLowCacheHitRatio, RedisHighEvictionRate, RedisBlockedClients, RedisRejectedConnections, RedisAofPersistenceFailure, RedisRdbPersistenceFailure e RedisHighCommandLatency.

Há regras de inibição para reduzir notificações relacionadas à indisponibilidade do Collector e do RabbitMQ, além de sobreposição dos alertas de memória do RabbitMQ, conforme seus matchers. Revisar inibições, limiares, roteamento e labels na evolução operacional para não suprimir incidentes independentes.

O token do bot é lido de arquivo privado. Em redes corporativas com inspeção TLS, a configuração local pode usar uma CA confiável via override ignorado pelo Git, mantendo a verificação TLS habilitada. O endereço Grafana com localhost funciona no host de desenvolvimento; em outros dispositivos e em ambientes remotos será necessário um endereço acessível e autenticado.

## 15. Integração com microsserviços e Starter

A instrumentação é responsabilidade do [diad-observability-starter](https://github.com/diogobackend/diad-observability-starter), que centraliza AutoConfiguration, logging declarativo (`@LogExecution`), logs textuais/JSON, mascaramento, MDC, contexto de trace, instrumentação HTTP, métricas e integração com OpenTelemetry, incluindo aplicações servlet e reativas conforme suporte da biblioteca.

A referência histórica de dependência é:

```kotlin
implementation("com.diadsimulation:diad-observability-starter:0.0.1-SNAPSHOT")
```

Confirmar a versão publicada no GitHub Packages e a configuração compatível no repositório da aplicação antes de atualizar dependências.

Exemplo de configuração local anteriormente utilizada no Auth Service (`src/main/resources/application.yml` do serviço):

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
  opentelemetry:
    tracing:
      export:
        otlp:
          endpoint: http://localhost:4318/v1/traces
```

A amostragem de 100% é útil em validações locais; o padrão histórico do Starter é 10%. A taxa de amostragem e os endpoints deverão ser ajustados por ambiente, sem assumir que a configuração histórica representa a última versão de Spring ou do Starter.

O registro histórico da documentação do Starter indicava 328 testes aprovados, 100% de cobertura de instruções, publicação no GitHub Packages e pipeline do Auth Service validado. Esses indicadores pertencem à última validação documentada da biblioteca, não a uma nova execução de testes deste repositório.

### Auth Service

Já foram validados no desenvolvimento local:

- comunicação OTLP e análise da telemetria;
- correlação de métricas com traces por exemplars;
- uso do PostgreSQL, migrations via Flyway e operações de cadastro/login;
- monitoramento técnico do serviço e dos recursos compartilhados.

### Contrato para os demais serviços

Cada aplicação deverá ter identificação própria, ambiente, propagação de contexto, configuração de endpoints, permissões específicas e métricas pertinentes. Migrations de negócio permanecerão no repositório do serviço. A integração com Kafka, RabbitMQ ou Redis será feita somente quando a necessidade funcional justificar seu uso.

## 16. PostgreSQL

**Status:** infraestrutura local implementada e validada.

Diretório: `databases/postgres/`.

A estratégia é **Database per service**. O servidor PostgreSQL 17 disponibiliza persistência relacional compartilhada fisicamente, com isolamento lógico de bancos/roles por serviço conforme as necessidades da plataforma. O compartilhamento do servidor não autoriza acesso indiscriminado às tabelas de outros domínios.

- Volume `postgres-data` em `/var/lib/postgresql/data`.
- Scripts de bootstrap em `databases/postgres/init/`.
- Credenciais locais não versionadas.
- Health check `pg_isready`.
- PostgreSQL Exporter com usuário de monitoramento e coleta pelo Prometheus.
- Dashboard dedicado com 19 painéis; 7 regras de alerta específicas.

A inicialização foi validada com integração do Auth Service, Flyway, cadastro/login e simulação de alerta/normalização. Os scripts do diretório de bootstrap são aplicáveis à inicialização de uma instância com diretório de dados vazio; alterações posteriores devem utilizar migrations e procedimentos explícitos, sem apagar o volume para atualizar um schema.

Em ambientes remotos: avaliar instância gerenciada versus operador Kubernetes, TLS, backups/PITR, réplica, failover, roles de aplicação e monitoramento, pool de conexões e políticas de manutenção. A criação do servidor e as migrations não devem disputar a propriedade dos mesmos objetos.

## 17. Kafka

**Status:** infraestrutura local implementada e validada.

Apache Kafka é destinado ao transporte de eventos de domínio, integração assíncrona e fluxos que necessitam retenção e reconsumo. Exemplos futuros de contratos: CandidateCreated, ApplicationRegistered, ApplicationStarted, ApplicationFinished, AnswerSubmitted, ScoreCalculated, RankingUpdated, PerformanceReportGenerated e PostExamWorkflowCompleted.

| Parâmetro | Configuração local |
|---|---|
| Modo | KRaft, broker/controller único |
| Listener interno | kafka:29092 |
| Listener externo | localhost:9092 |
| Controller interno | 9093 |
| Partições padrão | 3 |
| Replication factor | 1 |
| Min in-sync replicas | 1 |
| Criação automática de tópicos | Desabilitada |
| Retenção padrão | 168 horas (7 dias) |
| Segmento | 1 GiB |
| Heap | 512 MiB a 1 GiB |
| Volume | kafka-data |

O Kafbat Kafka UI permite inspeção de tópicos, mensagens, partições e grupos de consumidores. O Kafka Exporter expõe indicadores de brokers, consumer lag, disponibilidade e partições. O dashboard possui 16 painéis e as regras específicas totalizam 5.

Foram validados broker, criação explícita de tópicos, produção e consumo. Replicação 1 e transporte PLAINTEXT caracterizam o ambiente local, não uma arquitetura HA ou segura para exposição pública.

Próximos requisitos conforme arquitetura: autenticação SASL/TLS, ACLs, replicação entre zonas, configuração de ISR e idempotência, retenção por tópico, limites de tamanho, quotas, política de evolução de schema e responsabilidade pela criação dos tópicos.

## 18. RabbitMQ

**Status:** infraestrutura local implementada e validada.

Diretório: `messaging/rabbitmq/`.

RabbitMQ atende filas de trabalho, notificações, comandos assíncronos, retry e tratamento de falhas. Exemplos futuros: SendRegistrationEmail, SendExamReminder, SendResultAvailableNotification, SendPerformanceReport, RetryNotification e ReprocessFailedJob. Diferentemente do Kafka, uma fila de trabalho não deve ser tratada automaticamente como histórico durável de todos os eventos.

- Imagem com Management UI e plugin Prometheus.
- Plugins habilitados: management, prometheus, shovel e shovel management.
- Volume `rabbitmq-data`.
- Vhost local `diad`.
- Importação declarativa de `definitions.json` pelo serviço `rabbitmq-init` após o broker ficar saudável; espera-se que o init encerre com código 0.
- Filas de teste quorum duráveis, exchange direct, DLX e DLQ.
- Política de teste: limite de 3 entregas, retry dos tipos configurados com espera de 10 a 30 segundos, dead-letter strategy at-least-once, overflow reject-publish e max-length 10000.

Foram validados o funcionamento local das filas, produção/consumo, retry, DLQ e monitoramento. Há 20 painéis e 8 regras específicas. A coleta usa endpoints gerais e detalhados do plugin Prometheus, sem requisito de exporter separado.

As definições de teste (`diad.test.*`) servem à validação técnica. Não constituem filas funcionais definitivas. Filas quorum em um único nó não oferecem redundância real; em ambientes remotos, dimensionar cluster, políticas, permissões e publishers confirms/acknowledgements conforme garantias desejadas.

### Padrões de integração assíncrona

Kafka e RabbitMQ poderão ser utilizados com Outbox, Inbox, retry, idempotência, DLQ, Saga e Process Manager conforme a lógica de cada serviço. Não há garantia automática de exactly-once para efeitos de negócio apenas por utilizar um broker.

## 19. Redis

**Status:** infraestrutura local implementada e validada até a recuperação de uma interrupção controlada.

Diretório: `cache/redis/`.

| Configuração | Valor |
|---|---|
| Imagem | redis:8.12.2-alpine |
| Memória máxima Redis | 256 MiB |
| Eviction | allkeys-lru |
| Persistência | RDB + AOF |
| AOF fsync | everysec |
| RDB save | 900s/1 alteração; 300s/10; 60s/10000 |
| Rewrite AOF | 100% e tamanho mínimo de 64 MiB |
| Conexões máximas | 1000 |
| Slow log | 10000 microssegundos, até 128 registros |
| Volume | redis-data (/data) |

A memória máxima do Redis não equivale ao limite de memória total do container; considerar overhead, buffers e operações de persistência no dimensionamento.

### ACL

- Usuário default desabilitado.
- `diad_admin`: administração.
- `diad_cache`: operações autorizadas de cache sobre chaves `diad:*`.
- `diad_monitor`: comandos de diagnóstico exigidos pelo exporter, sem acesso de leitura/escrita aos valores das chaves.

Arquivos de referência: `redis-users.acl.example`, `redis.env.example` e `redis-exporter.env.example`. As cópias com credenciais ficam em `secrets/`.

### Monitoramento e validações

Redis Exporter em 9121, dashboard `diad-redis` com 22 painéis e 11 regras de alerta. Métricas acompanhadas: disponibilidade, memória utilizada/máxima, saturação, taxa de acerto, hits/misses, eviction, expiração, clientes, comandos, latência, CPU, tráfego, AOF, RDB, slowlog e erros de scrape.

- Conexões autenticadas e restrições de ACL verificadas.
- Expiração TTL e persistência após recriação controlada do container verificadas.
- Cache hit ratio de 80% observado em teste de tráfego controlado.
- Interrupção do Redis detectada por RedisUnavailable, com Telegram crítico, Redis DOWN no Grafana e exporter ainda acessível.
- Após reinício: Redis UP, coleta restabelecida, erros de scrape zerados, status AOF/RDB OK, 11 alertas inativos e mensagem de resolução recebida.

### Uso futuro pelas aplicações

Cache de consultas, rankings, dados temporários, controle de sessões ou rate limiting quando justificado. Usar namespace por aplicação/domínio, política de TTL e invalidação, proteção contra cache stampede, fonte de verdade definida e tratamento de indisponibilidade.

A política allkeys-lru permite expulsar até chaves sem TTL; dados insubstituíveis ou requisitos de não eviction não devem compartilhar indiscriminadamente essa instância. AOF everysec e RDB reduzem risco de perda, porém não substituem backup nem garantem perda zero.

## 20. Docker Compose

Arquivo canônico: `docker-compose.yml`. Compose integra 14 serviços contínuos e 1 serviço de inicialização, em uma rede bridge compartilhada. Configurações de infraestrutura são montadas separadamente dos volumes de dados.

- Health checks e dependências de inicialização quando aplicáveis.
- Restart policy `unless-stopped` para serviços contínuos; `rabbitmq-init` é execução pontual.
- Portas publicadas no loopback do host.
- Arquivos locais de credenciais carregados via env_file ou montados como arquivos privados.
- Overrides específicos do desenvolvedor permanecem fora do Git.

O Compose será preservado como ambiente rápido de desenvolvimento. Kubernetes constituirá um ambiente alternativo de implantação; não deverá reutilizar automaticamente os mesmos volumes, portas de exposição ou credenciais.

## 21. Redes e portas

Rede Compose: `diad-network`, driver bridge. A comunicação de container para container utiliza DNS pelo nome do serviço. Um aplicativo iniciado no IntelliJ utiliza o endereço de host publicado.

| Componente | Host (127.0.0.1) | Destino em rede Compose |
|---|---:|---|
| Collector OTLP gRPC | 4317 | otel-collector:4317 |
| Collector OTLP HTTP | 4318 | otel-collector:4318 |
| Collector Prometheus/health | Não publicado | otel-collector:8889 / :13133 |
| Prometheus | 9090 | prometheus:9090 |
| Grafana | 3000 | grafana:3000 |
| Loki | 3100 | loki:3100 |
| Tempo HTTP | 3200 | tempo:3200 |
| Tempo OTLP | Não publicado | tempo:4317 / :4318 |
| Alertmanager | 9093 | alertmanager:9093 |
| PostgreSQL | 5432 | postgres:5432 |
| PostgreSQL Exporter | 9187 | postgres-exporter:9187 |
| Kafka externo | 9092 | listener externo (localhost:9092 anunciado) |
| Kafka interno | Não publicado | kafka:29092 |
| Kafka controller | Não publicado | kafka:9093 |
| Kafka UI | 8085 | kafka-ui:8080 |
| Kafka Exporter | 9308 | kafka-exporter:9308 |
| RabbitMQ AMQP | 5672 | rabbitmq:5672 |
| RabbitMQ Management | 15672 | rabbitmq:15672 |
| RabbitMQ Prometheus | Não publicado | rabbitmq:15692 |
| Redis | 6379 | redis:6379 |
| Redis Exporter | 9121 | redis-exporter:9121 |

O controller Kafka 9093 é interno e não conflita com a porta 9093 do Alertmanager publicada no host.

No Kubernetes, usar Services e DNS do cluster, preferindo ClusterIP para comunicações internas e exposição controlada para interfaces de administração. Para coexistência com Compose, utilizar port-forward em portas locais alternativas quando necessário.

## 22. Execução local e comandos

### Pré-requisitos

Git, Docker Engine/Docker Desktop, Docker Compose v2 e terminal. Para executar microsserviços, observar os pré-requisitos de Java/Gradle nos repositórios correspondentes.

```powershell
git clone https://github.com/diogobackend/diad-platform-infra.git
cd diad-platform-infra
```

### Preparar configurações privadas

Em uma instalação nova, criar os arquivos a partir dos exemplos versionados e preencher valores próprios antes de iniciar a stack. Não sobrescrever arquivos existentes em uma instalação já configurada.

```powershell
New-Item -ItemType Directory -Force secrets | Out-Null
Copy-Item databases/postgres/postgres.env.example databases/postgres/postgres.env
Copy-Item databases/postgres/postgres-exporter.env.example secrets/postgres-exporter.env
Copy-Item messaging/rabbitmq/rabbitmq.env.example secrets/rabbitmq.env
Copy-Item cache/redis/redis-users.acl.example secrets/redis-users.acl
Copy-Item cache/redis/redis.env.example secrets/redis.env
Copy-Item cache/redis/redis-exporter.env.example secrets/redis-exporter.env
```

Os valores Redis das ACLs devem corresponder às credenciais dos arquivos env. Ajustar as credenciais PostgreSQL/exporter conforme os scripts de bootstrap; configurar `secrets/telegram-bot-token.txt` com o token do bot e o destinatário autorizado do Alertmanager. O override/CA corporativos são específicos de cada rede, quando exigidos.

### Subir e verificar

```powershell
docker compose config --quiet
docker compose up -d --build
docker compose ps -a
```

Os serviços contínuos devem estar em execução e saudáveis conforme seus health checks; `rabbitmq-init` pode aparecer como Exited (0).

### Interfaces locais

- Grafana: http://localhost:3000/
- Prometheus Targets: http://localhost:9090/targets
- Prometheus Alerts: http://localhost:9090/alerts
- Alertmanager: http://localhost:9093/
- Kafka UI: http://localhost:8085/
- RabbitMQ Management: http://localhost:15672/
- Redis Exporter: http://localhost:9121/metrics

### Operação e diagnóstico

```powershell
docker compose logs --tail=100 otel-collector
docker compose logs --tail=100 prometheus alertmanager
docker compose logs --tail=100 redis redis-exporter
docker stats
docker network inspect diad-network
docker compose exec redis sh -c 'redis-cli --user "$REDIS_USERNAME" ping'
```

Resultado esperado do Redis: `PONG`. O comando utiliza o usuário e a autenticação carregados no container.

```powershell
curl.exe -s http://localhost:9121/metrics | Select-String '^redis_up |^redis_exporter_last_scrape_error'
docker exec diad-prometheus promtool check config /etc/prometheus/prometheus.yml
docker exec diad-prometheus promtool check rules /etc/prometheus/rules/redis-alerts.yml
docker exec diad-prometheus promtool test rules /etc/prometheus/rules/redis-alerts.test.yml
docker exec diad-alertmanager amtool check-config /etc/alertmanager/config.yml
```

No resultado saudável: redis_up = 1 e redis_exporter_last_scrape_error = 0. A validação do Prometheus deve encontrar 5 arquivos e 41 regras.

```powershell
docker compose stop
docker compose start
docker compose restart prometheus alertmanager
docker compose up -d --no-deps redis-exporter
docker compose down
```

Use apenas o comando adequado à operação desejada; não execute toda a sequência indiscriminadamente. `docker compose down` mantém os volumes nomeados, enquanto `docker compose down -v` remove volumes gerenciados pelo projeto e pode destruir dados locais. Não utilizar a remoção de volumes como procedimento comum de reinicialização.

## 23. Kubernetes

**Etapa 268 — iniciada.** Cliente kubectl v1.36.1 e Kustomize v5.8.1 identificados; nenhum contexto configurado na última verificação. O cluster ainda precisa ser criado. A estratégia inicial é Docker Desktop com kind, condicionada aos recursos disponíveis e à compatibilidade do ambiente.

### Objetivos e recursos

| Área | Implementação planejada |
|---|---|
| Organização | Namespaces por responsabilidade/ambiente, labels e anotações consistentes |
| Workloads stateless | Deployments para componentes que não exigem identidade persistente |
| Workloads stateful | StatefulSets ou operadores suportados, quando a aplicação exigir identidade/armazenamento |
| Tarefas | Jobs para bootstrap/migrations quando apropriado; CronJobs para tarefas recorrentes |
| Comunicação | Services, DNS, Ingress/Gateway e controlador correspondente quando necessário |
| Configuração | ConfigMaps e Secrets; referência a secrets externos em ambientes remotos |
| Persistência | PVCs, StorageClasses, políticas de retenção e restauração |
| Saúde | Startup, readiness e liveness probes adequadas a cada componente |
| Recursos | CPU/memória requests e limits, quotas, limites de disco e análise de pressão de nó |
| Segurança | ServiceAccounts, RBAC, security contexts, políticas de admissão e NetworkPolicies (CNI compatível) |
| Disponibilidade | Réplicas, distribuição de pods, PDBs e HPA apenas para workloads elegíveis |

Proposta inicial de namespaces funcionais: `diad-observability`, `diad-data`, `diad-messaging` e `diad-applications`, com a separação dos ambientes remotos definida conforme seus clusters e requisitos de isolamento. Os nomes são uma decisão de projeto a validar na etapa 268.

### Sequência de implantação

1. Criar e validar o cluster local; confirmar capacidade de CPU, memória, disco e compatibilidade do kubectl.
2. Definir estrutura declarativa, namespaces e convenções de nomes.
3. Configurar armazenamento, secrets locais, DNS e Services.
4. Adaptar observabilidade e seu provisionamento, preservando dashboards e alertas.
5. Implantar PostgreSQL, Kafka, RabbitMQ e Redis localmente no cluster, inicialmente com topologias compatíveis com o ambiente de testes.
6. Integrar exporters, targets de coleta e métricas do cluster; avaliar kube-state-metrics, métricas dos nós e métricas necessárias ao HPA.
7. Validar Auth Service, conectividade, probes, persistência e recuperação após substituição de pods.
8. Aplicar restrições de acesso, recursos, exposição, políticas de rede e validar seu funcionamento.
9. Documentar execução, troubleshooting e reversão.

Uma configuração de múltiplos nós locais permitirá testar agendamento e distribuição, mas não equivale a múltiplas máquinas físicas ou zonas independentes.

### Diagnóstico inicial

```powershell
kubectl version --client
kubectl config get-contexts
kubectl config current-context
```

Após a criação do cluster:

```powershell
kubectl get nodes
kubectl get namespaces
kubectl get pods -A
kubectl get storageclass
```

Confirmar explicitamente o contexto antes de executar apply/delete. A stack Docker Compose não precisa ser removida para a criação do cluster; considerar a pressão de recursos ao operar as duas simultaneamente.

### Critérios de aceite

Cluster Ready; workloads saudáveis; Services resolvendo por DNS; segredos fora do Git; PVCs funcionais; métricas e alertas coletados; integração de referência funcional; recuperação validada sem perda indevida de dados. HPA, políticas e replicação só serão considerados concluídos após testes efetivos das funcionalidades aplicáveis.

## 24. Helm

**Etapa 269 — planejada.**

Helm gerenciará o empacotamento, parametrização e ciclo de vida de releases Kubernetes. Não criará recursos de rede ou banco gerenciado de nuvem que sejam responsabilidade do Terraform.

### Estratégia

- Utilizar charts oficiais ou mantidos pela comunidade quando adequados, com versões e dependências fixadas.
- Criar charts próprios somente para recursos específicos da DIAD ou lacunas justificadas.
- Manter templates, valores padrão seguros, overrides por ambiente e documentação dos parâmetros.
- Reutilizar dashboards, regras, configurações e definições existentes; estabelecer processo determinístico que evite divergência entre Compose e Helm.
- Segregar releases por componente ou domínio operacional considerando dependências e atualizações independentes.
- Validar renderização, schemas, compatibilidade de API e configuração antes da implantação.
- Manter credenciais fora dos values versionados e fornecer referências a Secrets existentes ou a mecanismos externos.

Comandos de referência para a etapa, após existirem charts:

```bash
helm lint <chart>
helm template <release> <chart> -f <values-do-ambiente>
helm upgrade --install <release> <chart> -n <namespace> -f <values-do-ambiente>
helm history <release> -n <namespace>
helm rollback <release> <revisao> -n <namespace>
```

Rollback de release não desfaz automaticamente migrations nem restaura dados de volumes. Atualizações de serviços stateful exigirão testes de compatibilidade, backup e estratégia própria.

**Aceite:** charts/values versionados, renderização validada, releases instaláveis e atualizáveis, rollback testado para mudanças apropriadas e resultados operacionais equivalentes à validação local da etapa 268.

## 25. Terraform e Infrastructure as Code

**Etapa 270 — planejada.**

Terraform será responsável pelo provisionamento, alteração controlada e gerenciamento do ciclo de vida de infraestrutura externa e compartilhada. Sua adoção complementa Docker Compose, Kubernetes e Helm, sem substituir suas responsabilidades.

### Escopo por domínio

| Domínio | Possíveis recursos Terraform |
|---|---|
| Fundação | Projetos/contas, tags, organização e recursos compartilhados |
| Redes | VPC/VNet, subnets, rotas, gateways, firewalls, endpoints privados e DNS |
| Identidade | IAM, roles, policies, identidades de workloads, acesso da CI |
| Cluster | Kubernetes gerenciado, node pools, autoscaling de nós, add-ons de fundação |
| PostgreSQL | Instância gerenciada, rede privada, parâmetros, criptografia, réplicas, backups e monitoramento |
| Kafka | Cluster gerenciado ou infraestrutura do broker; tópicos/ACLs se o provider suportar e forem recursos de plataforma |
| RabbitMQ | Broker gerenciado ou recursos de cluster/rede/armazenamento para uma solução autogerenciada |
| Redis/cache | Serviço gerenciado compatível com requisitos de versão, comandos, ACL, persistência e conectividade |
| Observabilidade | Object storage, identidade, rede, serviço gerenciado quando escolhido e infraestrutura dos backends |
| Segurança e secrets | Secret managers, KMS, políticas de acesso e integração com identidade |
| Exposição | Load balancers, DNS e gestão de certificados quando suportados |

Os recursos concretos dependem do provedor escolhido. Os serviços gerenciados não são necessariamente equivalentes à versão local nem suportam suas mesmas funcionalidades. A validação deverá verificar Kafka/KRaft, RabbitMQ/quorum/retry, Redis/ACL/persistência e extensões PostgreSQL antes de adotar serviços remotos. Custos e critérios operacionais participarão da decisão.

### Limite de propriedade entre ferramentas

| Recurso | Proprietário declarativo recomendado |
|---|---|
| Infraestrutura Docker local | Docker Compose |
| Rede, IAM, cluster, armazenamento remoto e instâncias gerenciadas | Terraform |
| Recursos Kubernetes e aplicações empacotadas | Helm, ou manifests específicos definidos por sua responsabilidade |
| Schema de negócio e migrations | Repositório do microsserviço/Flyway |
| Filas e tópicos de negócio | Contratos e processo de provisionamento definido com os donos dos domínios |
| Configurações, dashboards e regras de monitoramento | Repositório de infraestrutura, implantado pelo mecanismo do ambiente |
| Valores privados | Secret manager ou mecanismo seguro local |

Terraform poderá provisionar recursos de bootstrap e integrações de plataforma quando necessário. Caso seja adotado um provider Kubernetes/Helm, definir explicitamente a fronteira entre recursos gerenciados pelo Terraform e releases administrados diretamente pelo Helm. Evitar que dois controladores alterem o mesmo objeto.

### Organização proposta

```text
terraform/
├── bootstrap/          # backend remoto e pré-requisitos, quando aplicável
├── modules/
│   ├── network/
│   ├── kubernetes/
│   ├── identity/
│   ├── postgres/
│   ├── kafka/
│   ├── rabbitmq/
│   ├── redis/
│   ├── storage/
│   └── observability/
└── environments/
    ├── dev/
    ├── qa/
    └── prod/
```

Os módulos representam capacidades propostas. Não será obrigatório criar um módulo vazio ou um recurso cloud para cada componente; a estrutura final deve refletir as decisões de implantação. Usar variáveis tipadas e validadas, outputs necessários, versões de Terraform e providers, arquivos de configuração documentados e tags padronizadas.

### Estado, credenciais e ambientes

- State isolado por ambiente e por domínio operacional quando a separação reduzir o acoplamento e o impacto de mudanças.
- Backend remoto criptografado, com locking e controle de acesso conforme os mecanismos suportados pelo backend escolhido.
- Backup/versionamento do state e procedimento de recuperação.
- Arquivos de state, planos sensíveis, `.terraform/` e tfvars privados ignorados pelo Git; versionar `.terraform.lock.hcl`.
- Credenciais temporárias ou identidade federada (por exemplo, OIDC na CI quando suportado); não armazenar chaves fixas no código.
- Considerar que valores marcados sensitive ainda podem constar do state. Preferir referências a secrets e proteger state/plan como material sensível.
- Não utilizar workspaces como única fronteira de segurança entre DEV, QA e PROD.

### Fluxo de mudança

```mermaid
flowchart LR
    DEV[Alteração HCL] --> VAL[Fmt e validate]
    VAL --> PLAN[Terraform plan]
    PLAN --> REV[Revisão de mudanças e políticas]
    REV -->|Aprovado| APPLY[Apply do plano aprovado]
    APPLY --> TEST[Testes operacionais e monitoramento]
    REV -->|Rejeitado| DEV
```

Comandos futuros, no diretório raiz de cada ambiente:

```bash
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Não executar estes comandos como procedimento de instalação enquanto os arquivos, backend e provedor não estiverem definidos. O apply em ambiente remoto deverá consumir o plano revisado, com credenciais e controles de concorrência adequados. Um plano não garante ausência de impacto ou de drift posterior; mudanças destrutivas exigem revisão específica. Não automatizar `terraform destroy` para ambientes persistentes.

### Sequência e aceite

1. Registrar ADR com provedor, ambientes, escopo e decisão de serviços gerenciados versus autogerenciados.
2. Preparar ferramentas locais e configuração do backend de state/identidades.
3. Implementar módulos de fundação, rede, identidade e cluster.
4. Provisionar os recursos de dados, mensageria e observabilidade selecionados.
5. Integrar outputs necessários e referências seguras às configurações de implantação.
6. Validar criação, idempotência (plan sem mudança inesperada), mudanças controladas, recuperação de state e isolamento entre ambientes.
7. Integrar plan/apply ao CI/CD sem colocar credenciais e state no Git.

O cluster local das etapas 268 e 269 não deverá depender de uma conta de nuvem. A maior parte da implantação física do Terraform em DEV/QA/PROD ficará condicionada a uma escolha real de provedor, permissões, orçamento e autorização de provisionamento. Se não houver nuvem disponível, declarar a etapa como validada apenas no escopo efetivamente testado.

## 26. Segurança e governança

### Controles locais existentes

- Portas publicadas no loopback (não para exposição pública).
- Configurações declarativas versionadas, volumes separados e health checks.
- Arquivos privados ignorados pelo Git.
- ACL Redis com menor privilégio, usuário default desabilitado e acesso de monitoramento segregado.
- Credenciais do PostgreSQL, RabbitMQ, Redis e bot gerenciadas fora do código.
- Mascaramento de dados sensíveis no Starter como responsabilidade da instrumentação.

### Controles a implementar e validar

- TLS (e mTLS quando necessário) entre componentes em redes não confiáveis e autenticação nos endpoints de gerenciamento/telemetria.
- IAM/RBAC por ambiente, identidade de máquina, rotação e revogação de credenciais, MFA para administração humana.
- Secrets externos e criptografia em trânsito e repouso, inclusive state Terraform e backups.
- Policies de acesso, NetworkPolicies, perfis de segurança de pods e execução com privilégio mínimo conforme compatibilidade.
- Scan de vulnerabilidades e segredos em CI, revisão de imagens e dependências, fixação de versões e política de atualização.
- Trilha de auditoria, autorização de mudanças, controle de destinatários dos alertas e acesso aos dashboards.
- Políticas de retenção e minimização de dados pessoais. Não inserir senhas, tokens, CPF completo ou payloads sensíveis em logs/labels indiscriminadamente.

### Limitações do ambiente local

Loki opera sem autenticação própria; Kafka usa PLAINTEXT; comunicação OTLP e exporter PostgreSQL usam configurações locais sem TLS; interfaces de administração são restritas ao host, mas isso não constitui perímetro de segurança suficiente para produção. Qualquer exposição pública deve ser evitada até a implantação dos controles adequados.

## 27. Persistência e recuperação

### Volumes atuais

| Serviço | Volume Compose |
|---|---|
| PostgreSQL | postgres-data |
| Kafka | kafka-data |
| RabbitMQ | rabbitmq-data |
| Redis | redis-data |
| Prometheus | prometheus-data |
| Grafana | grafana-data |
| Loki | loki-data |
| Tempo | tempo-data |
| Alertmanager | alertmanager-data |

A persistência local preserva dados quando a recriação mantém o volume. A validação de recuperação do Redis e do PostgreSQL não demonstra resiliência à perda do disco/host. Volumes Docker, PVCs e replicação não equivalem a backups independentes.

### Plano futuro de recuperação

| Componente | Estratégia a avaliar |
|---|---|
| PostgreSQL | Backups consistentes, WAL/PITR, testes de restore e migrations |
| Kafka | Replicação, retenção, recuperação de tópicos/offsets, estratégia cross-cluster se requerida |
| RabbitMQ | Exportação de definições e procedimento suportado de recuperação de dados/topologia |
| Redis | Backup de RDB/AOF quando necessário, teste de restore e política por tipo de dado |
| Prometheus/Loki/Tempo | Política de retenção, storage remoto quando adequado e estratégia de restauração |
| Grafana/Alertmanager | Provisionamento declarativo, backup dos dados de configuração/estado que não estão no Git |
| Kubernetes | Inventário declarativo, snapshots/backups de PVCs e reconstrução do cluster |
| Terraform | Backend protegido, versionamento/backup e recuperação do state |

Definir RPO (perda de dados aceitável), RTO (tempo para recuperação), responsáveis, frequência e retenção por componente e ambiente. Testar restauração de verdade em ambiente isolado; sucesso de backup sem restore validado não encerra a etapa.

## 28. Escalabilidade e confiabilidade

A arquitetura local utiliza instâncias únicas dos principais serviços e é otimizada para experimentação, não para alta disponibilidade.

| Componente | Evolução possível |
|---|---|
| Collector | Réplicas, filas, controle de memória, estratégia de recepção e exportação |
| Prometheus | Dimensionar ingestão de séries, regras, storage e arquitetura de HA/deduplicação conforme demanda |
| Loki/Tempo | Storage adequado a múltiplas instâncias, retenção, arquitetura distribuída conforme volume |
| PostgreSQL | Réplicas, failover, pool de conexões, índices e dimensionamento |
| Kafka | Brokers/controllers distribuídos, replication factor/ISR adequados e particionamento |
| RabbitMQ | Cluster com quorum real, distribuição e políticas de filas |
| Redis | Replicação/failover ou cluster quando aplicável, memória e política de eviction |
| Microsserviços | Réplicas, HPA, balanceamento, limites e proteção contra sobrecarga |

HPA não deve ser aplicado indiscriminadamente a bancos/brokers: os serviços stateful necessitam mecanismos de replicação, eleição e rebalanceamento próprios. PDBs tratam interrupções voluntárias, não garantem disponibilidade contra toda falha.

Definir SLIs/SLOs e capacidade a partir de volume real de requisições, eventos, concorrência, CPU, memória, I/O, cardinalidade e retenção de telemetria. Usar métricas para estabelecer limiares de alerta, janelas, budgets e planos de ação; não presumir metas produtivas antes de medições.

## 29. CI/CD

**Etapa 271 — planejada.**

GitHub Actions automatizará validações e implantações, mantendo revisões e ambientes segregados.

### Integração contínua

- Validar YAML, JSON e Compose sem imprimir configurações resolvidas contendo senhas.
- Validar configurações de Collector, Prometheus, Alertmanager, Loki, Tempo e serviços com as ferramentas adequadas às respectivas versões.
- Executar testes de regras de alerta (promtool test rules) e verificações de consistência de dashboards.
- Validar manifests, Helm lint/render e compatibilidade com as APIs do Kubernetes.
- Executar terraform fmt/validate e plan controlado quando o provedor/backend estiver definido.
- Verificar vulnerabilidades, secrets, dependências e políticas.
- Executar smoke tests da infraestrutura local/cluster efêmero quando os recursos da CI permitirem.

### Entrega contínua

```mermaid
flowchart LR
    PR[Pull request] --> CI[Checks e testes]
    CI --> REV[Revisão e branch protegida]
    REV --> DEV[DEV]
    DEV --> QA[QA]
    QA --> APR[Aprovação para PROD]
    APR --> PROD[PROD]
    PROD --> MON[Verificar saúde e monitoramento]
```

Proposta: PR sem apply produtivo; a mudança de infraestrutura externa passa pelo Terraform plan/apply em fluxo revisado, e a implantação dos workloads passa por releases Helm. Testar e promover a mesma versão de artefatos quando aplicável, com valores por ambiente. A ordem exata dos jobs dependerá das dependências e dos contratos de cada alteração.

Utilizar credenciais temporárias, environments protegidos, concorrência por ambiente/state, registros de auditoria e aprovações. Separar rollback de workloads, correção de infraestrutura e recuperação dos dados: são procedimentos diferentes.

## 30. Estratégia de validação

| Nível | Critério |
|---|---|
| Configuração | Sintaxe e parâmetros válidos nas versões fixadas |
| Inicialização | Containers/pods prontos, dependências disponíveis, init jobs concluídos |
| Contrato | Operações básicas de banco, cache, produção/consumo e OTLP |
| Integração | Métricas, dashboards, regras, logs, traces e correlações |
| Incidente | Falha controlada, detecção, roteamento, investigação e resolução |
| Persistência | Reinício/recriação com dados mantidos nos cenários esperados |
| Segurança | Acessos permitidos/negados, ausência de segredos versionados e controles por ambiente |
| Resiliência | Falhas de pods, nós, serviços ou dependências conforme topologia |
| Carga | Latência, throughput, erros, consumo e capacidade sem comprometer consistência |
| Recuperação | RPO/RTO verificados por restauração em ambiente isolado |
| IaC e releases | Provisionamento reprodutível, drift controlado, alteração e rollback testados |

A validação de uma falha real não significa que todas as regras de alerta tenham sido disparadas individualmente. Os testes sintéticos das regras complementam as validações operacionais, e as regras novas devem incluir cenários de ativação, não ativação, limiares e recuperação quando pertinentes.

Registrar evidências de cada etapa com comandos, resultados esperados/observados, versão, contexto e data, preservando dados privados. Documentar runbooks para incidentes, atualização, provisionamento e restauração.

## 31. Roadmap de desenvolvimento

A criação do cluster, Helm e Terraform foram explicitamente incorporados como fases independentes; CI/CD e consolidação foram separados para refletir melhor o novo escopo. Os identificadores das etapas locais já concluídas permanecem históricos.

### Fases 1 a 10 — infraestrutura local

| Fase | Entrega | Status |
|---|---|---|
| 1 | Fundação, Git, Compose, rede e configuração | Concluída |
| 2 | OpenTelemetry Collector e pipelines OTLP | Concluída |
| 3 | Prometheus e coleta centralizada | Concluída |
| 4 | Grafana, datasources e dashboards | Concluída |
| 5 | Loki e pipeline de logs | Concluída no escopo local |
| 6 | Tempo, tracing e armazenamento | Concluída |
| 7 | Correlação de sinais, exemplars e alertas integrados | Concluída |
| 8 | PostgreSQL, exporter, persistência, integração Auth Service e alertas | Concluída |
| 9 | Kafka e RabbitMQ, interfaces operacionais, persistência, mensageria e monitoramento | Concluída |
| 10 (etapa 267) | Redis, ACL, TTL, persistência, exporter, dashboard, regras e validação de falha | Concluída |

A conclusão se refere à infraestrutura local. Integrações com microsserviços futuros, cenários de carga e requisitos de produção não são considerados automaticamente concluídos.

### Fase 11 — Etapa 268: Kubernetes

- [x] Validar instalação do kubectl e Kustomize.
- [ ] Criar/validar cluster local.
- [ ] Definir estrutura, namespaces, workloads, Services e ConfigMaps.
- [ ] Configurar secrets, storage e probes.
- [ ] Implantar observabilidade, PostgreSQL, Kafka, RabbitMQ e Redis.
- [ ] Validar acesso, integração, persistência e recuperação.
- [ ] Configurar recursos, políticas, exposição e escalabilidade aplicável.
- [ ] Validar telemetria do cluster.

### Fase 12 — Etapa 269: Helm

- [ ] Selecionar estratégia de charts e releases.
- [ ] Parametrizar componentes e valores por ambiente.
- [ ] Reutilizar configurações, dashboards e regras existentes.
- [ ] Validar lint, templates, implantação, atualização e rollback.
- [ ] Consolidar a fonte declarativa por recurso e remover duplicação.

### Fase 13 — Etapa 270: Terraform

- [ ] Decidir provedor e arquitetura dos ambientes (ADR).
- [ ] Preparar backend/state, identidade, versões e governança.
- [ ] Criar módulos de fundação, rede, cluster e segurança.
- [ ] Provisionar recursos de PostgreSQL, Kafka, RabbitMQ, Redis, armazenamento e observabilidade conforme arquitetura escolhida.
- [ ] Integrar a infraestrutura provisionada aos releases.
- [ ] Validar plan, apply, idempotência, isolamento e recuperação de state.
- [ ] Documentar custos e limitações do escopo provisionado.

### Fase 14 — Etapa 271: CI/CD

- [ ] Configurar GitHub Actions e branches/environments protegidos.
- [ ] Automatizar testes e validações da stack local.
- [ ] Automatizar validações Kubernetes, Helm e Terraform.
- [ ] Implementar análise de segurança e segredos.
- [ ] Configurar workflows de plan/apply, releases e promoção de ambientes conforme disponibilidade.
- [ ] Validar reversão, registros e notificações.

### Fase 15 — Etapa 272: consolidação

- [ ] Definir SLOs, capacidade, RPO/RTO e políticas de retenção.
- [ ] Realizar testes de carga, resiliência e restauração.
- [ ] Consolidar segurança, RBAC/IAM, TLS e revisão de credenciais.
- [ ] Revisar topologias HA, custo, compatibilidade e observabilidade.
- [ ] Documentar runbooks, arquitetura, onboarding e procedimentos de recuperação.
- [ ] Realizar revisão final de prontidão do ambiente alvo e registrar limitações.

## 32. Status atual

**10 de 15 macroetapas concluídas; fase 11 iniciada.**

| Indicador | Percentual |
|---|---:|
| Macroetapas concluídas | 66,7% |
| Macroetapas ainda não concluídas | 33,3% |
| Infraestrutura local prevista nas fases 1–10 | 100% |

A estimativa anterior de 83,3% correspondia a 10 de 12 fases. O novo percentual de 66,7% decorre de ampliação do roadmap e separação das etapas futuras, não de regressão ou perda do trabalho realizado. Trata-se de contagem de fases com peso igual, não de estimativa de esforço, prazo ou prontidão produtiva.

```text
Concluído   [##########-----]  10/15
Restante    [----------#####]   5/15
```

### Evolução prevista por conclusão de fase

| Marco | Fases concluídas | Percentual |
|---|---:|---:|
| Estado atual | 10/15 | 66,7% |
| Kubernetes | 11/15 | 73,3% |
| Helm | 12/15 | 80,0% |
| Terraform | 13/15 | 86,7% |
| CI/CD | 14/15 | 93,3% |
| Consolidação | 15/15 | 100% |

### Situação operacional atual

- 14 serviços contínuos definidos no Compose e um init job RabbitMQ.
- Telemetria integrada com Prometheus, Loki, Tempo e Grafana.
- 10 dashboards de infraestrutura/observabilidade e 128 painéis de nível superior nos JSONs verificados.
- 41 regras de alerta carregadas, distribuídas em cinco arquivos.
- PostgreSQL, Kafka, RabbitMQ e Redis operacionais em desenvolvimento local.
- Alertas críticos e resoluções via Telegram validados em cenários controlados.
- Kubernetes: cliente instalado; cluster ainda não configurado.
- Helm, Terraform, CI/CD, HA e ambientes remotos: não implementados ou não validados como infraestrutura produtiva.

**Próximo passo imediato:** etapa 268.2 — configurar o cluster Kubernetes local no Docker Desktop, avaliar kind e validar os nós com kubectl.

## 33. Repositórios relacionados

| Repositório | Responsabilidade |
|---|---|
| [diad-simulation-platform](https://github.com/diogobackend/diad-simulation-platform) | Documentação e visão global da plataforma |
| [diad-platform-infra](https://github.com/diogobackend/diad-platform-infra) | Infraestrutura compartilhada |
| [diad-observability-starter](https://github.com/diogobackend/diad-observability-starter) | Instrumentação compartilhada |
| [dia-d-auth-service](https://github.com/diogobackend/dia-d-auth-service) | Autenticação e autorização |
| `diad-config-server` | Configuração centralizada |
| `diad-shared-contracts` | Contratos compartilhados |
| `diad-api-gateway` | Entrada única e roteamento |
| `diad-candidate-service` | Cadastro e perfil do candidato |
| `diad-exam-service` | Estrutura e políticas de provas |
| `diad-question-service` | Banco de questões |
| `diad-application-service` | Aplicação de provas |
| `diad-answer-service` | Respostas |
| `diad-security-service` | Integridade das sessões |
| `diad-scoring-service` | Correção e pontuação |
| `diad-ranking-service` | Rankings |
| `diad-performance-service` | Relatórios e desempenho |
| `diad-communication-service` | Comunicações |
| `diad-orchestrator-service` | Workflows distribuídos |
| `diad-web` | Frontend |

Os nomes sem link representam serviços previstos na documentação global; a tabela não pressupõe que todos já estejam criados ou integrados.

---

**Dia D Simulation Platform**

> Viva o dia antes dele chegar.
