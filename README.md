# DIAD Platform Infra

Doc do projeto: https://github.com/diogobackend/diad-simulation-platform


Repositório responsável pela infraestrutura compartilhada da **Dia D Simulation Platform**, centralizando os componentes necessários para execução, comunicação, observabilidade, monitoramento e escalabilidade dos microservices.

---

## Sumário

1. [Sobre](#1---sobre)
2. [Objetivos](#2---objetivos)
3. [Responsabilidades](#3---responsabilidades)
4. [Arquitetura da infraestrutura](#4---arquitetura-da-infraestrutura)
5. [Stack técnica](#5---stack-técnica)
6. [Estrutura do repositório](#6---estrutura-do-repositório)
7. [Observabilidade](#7---observabilidade)
8. [OpenTelemetry Collector](#8---opentelemetry-collector)
9. [Prometheus](#9---prometheus)
10. [Grafana](#10---grafana)
11. [Loki](#11---loki)
12. [Tempo](#12---tempo)
13. [Integração com os microservices](#13---integração-com-os-microservices)
14. [Integração com o Observability Starter](#14---integração-com-o-observability-starter)
15. [Banco de dados](#15---banco-de-dados)
16. [Mensageria](#16---mensageria)
17. [Cache](#17---cache)
18. [Docker e Docker Compose](#18---docker-e-docker-compose)
19. [Kubernetes](#19---kubernetes)
20. [Redes e portas](#20---redes-e-portas)
21. [Execução local](#21---execução-local)
22. [Comandos úteis](#22---comandos-úteis)
23. [Segurança](#23---segurança)
24. [Persistência de dados](#24---persistência-de-dados)
25. [Escalabilidade e disponibilidade](#25---escalabilidade-e-disponibilidade)
26. [Integração contínua](#26---integração-contínua)
27. [Roadmap de desenvolvimento](#27---roadmap-de-desenvolvimento)
28. [Status atual](#28---status-atual)
29. [Repositórios relacionados](#29---repositórios-relacionados)

---

## 1 - Sobre

O `diad-platform-infra` é responsável por disponibilizar e padronizar a infraestrutura técnica utilizada pelos microservices da Dia D Simulation Platform.

O objetivo é evitar que cada microservice tenha sua própria implementação de infraestrutura compartilhada, garantindo ambientes consistentes, integração padronizada e facilidade de manutenção.

A infraestrutura será desenvolvida incrementalmente, acompanhando a evolução dos serviços e suas necessidades técnicas.

Inicialmente, o foco será a observabilidade, permitindo que os microservices tenham seus logs, métricas e traces coletados, centralizados e disponibilizados para análise.

Posteriormente, serão incorporados componentes relacionados a bancos de dados, mensageria, cache, orquestração de containers e escalabilidade.

Este repositório não é um microservice de negócio e não possui aplicação Spring Boot própria.

---

## 2 - Objetivos

Principais objetivos:

- centralizar a infraestrutura compartilhada;
- padronizar ambientes de desenvolvimento;
- simplificar a execução local dos microservices;
- disponibilizar observabilidade centralizada;
- coletar métricas das aplicações;
- coletar traces distribuídos;
- centralizar logs;
- correlacionar informações entre serviços;
- disponibilizar dashboards operacionais;
- identificar falhas e gargalos;
- disponibilizar infraestrutura de mensageria;
- disponibilizar bancos de dados;
- disponibilizar infraestrutura de cache;
- permitir escalabilidade horizontal;
- facilitar testes de integração;
- preparar a plataforma para ambientes produtivos;
- reduzir duplicação de configurações;
- garantir segurança por padrão.

---

## 3 - Responsabilidades

O `diad-platform-infra` será responsável por:

- Docker Compose;
- configurações de infraestrutura;
- redes Docker;
- volumes persistentes;
- OpenTelemetry Collector;
- Prometheus;
- Grafana;
- Loki;
- Tempo;
- PostgreSQL;
- Apache Kafka;
- RabbitMQ;
- Redis;
- Kubernetes;
- dashboards;
- monitoramento;
- alertas operacionais;
- configurações de coleta de telemetria.

O repositório não deverá:

- implementar regras de negócio;
- executar casos de uso;
- controlar autenticação de usuários da plataforma;
- substituir o API Gateway;
- substituir o Config Server;
- coordenar workflows de negócio;
- compartilhar entidades de domínio entre microservices;
- armazenar credenciais diretamente no código-fonte.

---

## 4 - Arquitetura da infraestrutura

A arquitetura será organizada em componentes especializados.

```mermaid
flowchart TD
    A[DIAD Microservices] --> B[Observability Starter]

    B --> C[OpenTelemetry Collector]
    B --> D[Prometheus Endpoint]
    B --> E[Application Logs]

    C --> F[Tempo]
    C --> G[Prometheus]
    C --> H[Loki]

    D --> G
    E --> H

    F --> I[Grafana]
    G --> I
    H --> I

    A --> J[PostgreSQL]
    A --> K[Kafka]
    A --> L[RabbitMQ]
    A --> M[Redis]
```

A arquitetura acima representa a topologia planejada.

Os mecanismos específicos de coleta de logs e métricas serão definidos durante a implementação de cada componente, evitando duplicação de telemetria.

### Separação de responsabilidades

| Componente | Responsabilidade |
|---|---|
| Microservices | Regras de negócio |
| Observability Starter | Instrumentação das aplicações |
| OpenTelemetry Collector | Recepção e processamento de telemetria |
| Prometheus | Armazenamento e consulta de métricas |
| Loki | Armazenamento e consulta de logs |
| Tempo | Armazenamento e consulta de traces |
| Grafana | Visualização e dashboards |
| PostgreSQL | Persistência relacional |
| Kafka | Eventos de domínio |
| RabbitMQ | Filas de trabalho |
| Redis | Cache e operações de baixa latência |
| Kubernetes | Orquestração de containers |

---

## 5 - Stack técnica

| Tecnologia | Finalidade |
|---|---|
| Docker | Containerização |
| Docker Compose | Execução integrada da infraestrutura |
| Kubernetes | Orquestração de containers |
| OpenTelemetry | Padronização de telemetria |
| OpenTelemetry Collector | Coleta e processamento de telemetria |
| Prometheus | Monitoramento de métricas |
| Grafana | Dashboards e visualização |
| Loki | Centralização de logs |
| Tempo | Tracing distribuído |
| PostgreSQL | Banco de dados relacional |
| Apache Kafka | Event-driven architecture |
| RabbitMQ | Mensageria e filas |
| Redis | Cache e estruturas de dados em memória |
| YAML | Configuração declarativa |
| GitHub Actions | Integração contínua |

Versão inicial utilizada:

| Componente | Versão |
|---|---|
| OpenTelemetry Collector Contrib | 0.144.0 |

As versões dos demais componentes serão definidas durante suas respectivas implementações.

---

## 6 - Estrutura do repositório

Estrutura atual:

```text
diad-platform-infra/
├── .gitignore
├── README.md
├── docker-compose.yml
└── observability/
    └── otel-collector/
        └── config.yml
```

Estrutura planejada:

```text
diad-platform-infra/
├── .github/
│   └── workflows/
├── observability/
│   ├── otel-collector/
│   │   └── config.yml
│   ├── prometheus/
│   │   └── prometheus.yml
│   ├── grafana/
│   │   ├── dashboards/
│   │   └── provisioning/
│   │       ├── dashboards/
│   │       └── datasources/
│   ├── loki/
│   │   └── config.yml
│   └── tempo/
│       └── config.yml
├── databases/
│   └── postgres/
├── messaging/
│   ├── kafka/
│   └── rabbitmq/
├── cache/
│   └── redis/
├── kubernetes/
├── scripts/
├── docs/
├── .env.example
├── .gitignore
├── docker-compose.yml
└── README.md
```

A estrutura será expandida incrementalmente conforme os componentes forem implementados.

---

## 7 - Observabilidade

A observabilidade da plataforma será baseada em três pilares:

```text
Logs
Métricas
Traces
```

### Logs

Responsáveis por registrar acontecimentos relevantes durante a execução das aplicações.

Exemplos:

- execução de casos de uso;
- execução de Controllers;
- erros;
- exceções;
- requisições HTTP;
- operações de integração;
- eventos de segurança;
- processamento de workflows.

### Métricas

Responsáveis por representar quantitativamente o comportamento dos serviços.

Exemplos:

- quantidade de requisições;
- tempo de resposta;
- taxa de erros;
- consumo de memória;
- utilização de CPU;
- quantidade de threads;
- conexões com banco de dados;
- utilização de pools;
- disponibilidade dos serviços.

### Traces

Responsáveis por acompanhar o percurso de uma operação entre componentes distribuídos.

Exemplo:

```text
API Gateway
    |
    v
Auth Service
    |
    v
Candidate Service
    |
    v
PostgreSQL
```

Cada componente instrumentado poderá contribuir com spans associados ao mesmo trace.

Isso permitirá identificar:

- serviços envolvidos;
- duração das operações;
- dependências entre componentes;
- gargalos;
- falhas;
- chamadas externas;
- propagação de contexto.

### Correlação de informações

Identificadores utilizados:

```text
traceId
spanId
correlationId
```

O objetivo é permitir a investigação de uma operação utilizando logs, métricas e traces relacionados ao mesmo contexto, quando esses dados estiverem disponíveis.

---

## 8 - OpenTelemetry Collector

O OpenTelemetry Collector é responsável por receber, processar e encaminhar dados de telemetria.

É o primeiro componente implementado neste repositório.

### Responsabilidades

- receber métricas;
- receber traces;
- receber logs;
- processar telemetria;
- agrupar registros em batches;
- encaminhar informações para sistemas especializados;
- centralizar configurações de exportação.

### Protocolos

| Protocolo | Porta |
|---|---:|
| OTLP gRPC | 4317 |
| OTLP HTTP | 4318 |

### Endpoints OTLP HTTP

```text
http://localhost:4318/v1/traces
http://localhost:4318/v1/metrics
http://localhost:4318/v1/logs
```

### Pipeline de processamento

```mermaid
flowchart LR
    A[Receivers] --> B[Processors]
    B --> C[Exporters]
```

### Receivers

Recebem informações enviadas pelas aplicações instrumentadas.

### Processors

Processam os dados antes de encaminhá-los.

Exemplos:

- batch;
- filtragem;
- enriquecimento;
- transformação;
- controle de recursos.

### Exporters

Encaminham os dados para seus respectivos destinos.

Inicialmente, está sendo utilizado o exporter `debug`, permitindo validar o recebimento da telemetria antes da integração com os componentes de armazenamento.

### Configuração atual

Arquivo:

```text
observability/otel-collector/config.yml
```

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318

processors:
  batch:

exporters:
  debug:
    verbosity: basic

service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [debug]

    metrics:
      receivers: [otlp]
      processors: [batch]
      exporters: [debug]

    logs:
      receivers: [otlp]
      processors: [batch]
      exporters: [debug]
```

### Validações realizadas

- inicialização do container;
- funcionamento do receptor OTLP gRPC;
- funcionamento do receptor OTLP HTTP;
- recebimento de métricas;
- recebimento de traces;
- integração com o Auth Service;
- processamento de telemetria pelo exporter debug.

A recepção efetiva de logs das aplicações ainda deverá ser validada.

---

## 9 - Prometheus

O Prometheus será responsável pelo monitoramento, armazenamento e consulta de métricas dos microservices.

### Responsabilidades previstas

- coletar métricas;
- armazenar séries temporais;
- disponibilizar consultas PromQL;
- monitorar aplicações;
- identificar aumento de latência;
- identificar aumento de erros;
- monitorar recursos da JVM;
- monitorar disponibilidade;
- disponibilizar métricas ao Grafana.

### Métricas previstas

```text
http_server_requests_seconds_count
http_server_requests_seconds_sum
http_server_requests_seconds_max

jvm_memory_used_bytes
jvm_memory_max_bytes
jvm_threads_live_threads

process_cpu_usage
system_cpu_usage

hikaricp_connections_active
hikaricp_connections_idle
hikaricp_connections_pending
```

Os nomes disponíveis dependerão das instrumentações habilitadas em cada aplicação.

### Fluxo previsto

```mermaid
flowchart LR
    A[Microservices] --> B[Prometheus]
    C[OpenTelemetry Collector] --> B
    B --> D[Grafana]
```

A estratégia definitiva de coleta será configurada para evitar duplicação das mesmas métricas.

Status: **Pendente de implementação.**

---

## 10 - Grafana

O Grafana será responsável pela visualização centralizada das informações operacionais da plataforma.

### Responsabilidades previstas

- disponibilizar dashboards;
- visualizar métricas;
- consultar logs;
- consultar traces;
- correlacionar informações;
- identificar gargalos;
- acompanhar disponibilidade;
- acompanhar desempenho;
- configurar alertas;
- facilitar investigações de incidentes.

### Datasources previstos

| Datasource | Finalidade |
|---|---|
| Prometheus | Métricas |
| Loki | Logs |
| Tempo | Traces |

### Dashboards previstos

#### Visão geral da plataforma

- microservices disponíveis;
- quantidade de requisições;
- taxa de erros;
- latência;
- consumo de recursos;
- disponibilidade.

#### JVM

- utilização de heap;
- utilização de memória;
- garbage collection;
- threads;
- CPU.

#### HTTP

- requisições por segundo;
- status HTTP;
- tempo de resposta;
- percentis de latência;
- endpoints com maior volume;
- endpoints com maior quantidade de erros.

#### Banco de dados

- conexões ativas;
- conexões disponíveis;
- conexões pendentes;
- saturação do pool;
- desempenho de operações instrumentadas.

#### Mensageria

- mensagens produzidas;
- mensagens consumidas;
- consumer lag;
- filas;
- retries;
- DLQ.

#### Workflows distribuídos

- workflows iniciados;
- workflows concluídos;
- workflows com falha;
- duração;
- tentativas;
- etapas pendentes.

Os dashboards serão versionados neste repositório sempre que possível.

Status: **Pendente de implementação.**

---

## 11 - Loki

O Loki será responsável pelo armazenamento e consulta centralizada dos logs.

### Responsabilidades previstas

- centralizar logs dos microservices;
- consultar logs por serviço;
- consultar logs por período;
- identificar erros;
- investigar exceções;
- correlacionar logs com traces;
- disponibilizar consultas LogQL;
- disponibilizar informações ao Grafana.

### Campos de interesse

```text
serviceName
environment
level
timestamp
traceId
spanId
correlationId
message
```

A identificação do serviço e do ambiente deverá ser fornecida pela estratégia de coleta configurada.

### Exemplos de consultas planejadas

Consultar logs do Auth Service:

```logql
{service_name="diad-auth-service"}
```

Consultar erros:

```logql
{service_name="diad-auth-service"} |= "[ERROR]"
```

Consultar uma operação específica:

```logql
{service_name="diad-auth-service"} |= "traceId=example"
```

Os exemplos poderão ser ajustados conforme os labels definidos na implementação.

Identificadores de alta cardinalidade, como traceId e correlationId, não deverão ser utilizados indiscriminadamente como labels indexados.

Status: **Pendente de implementação.**

---

## 12 - Tempo

O Tempo será responsável pelo armazenamento e consulta de traces distribuídos.

### Responsabilidades previstas

- receber traces;
- armazenar spans;
- reconstruir operações distribuídas;
- identificar dependências;
- analisar duração de chamadas;
- identificar gargalos;
- identificar falhas;
- disponibilizar traces ao Grafana.

### Exemplo de trace distribuído

```text
Trace
├── API Gateway
├── Auth Service
│   └── Operação de banco de dados
└── Candidate Service
    └── Operação de banco de dados
```

A presença de cada span dependerá da instrumentação habilitada nos serviços.

### Fluxo previsto

```mermaid
flowchart LR
    A[Microservices] --> B[OpenTelemetry Collector]
    B --> C[Tempo]
    C --> D[Grafana]
```

Status: **Pendente de implementação.**

---

## 13 - Integração com os microservices

Todos os microservices poderão utilizar a infraestrutura disponibilizada neste repositório.

A integração será realizada de acordo com as responsabilidades e necessidades de cada serviço.

Exemplo:

```mermaid
flowchart TD
    A[Auth Service]
    B[Candidate Service]
    C[Exam Service]
    D[Application Service]
    E[Orchestrator Service]

    A --> F[Observability Infrastructure]
    B --> F
    C --> F
    D --> F
    E --> F
```

Cada microservice deverá possuir:

- nome de aplicação próprio;
- identificação consistente;
- configurações por ambiente;
- instrumentação de observabilidade;
- propagação de contexto;
- configuração de endpoints de integração;
- isolamento das responsabilidades de negócio.

### Integração atual

O primeiro microservice integrado é:

```text
diad-auth-service
```

Integrações já validadas:

- exportação de métricas via OTLP;
- exportação de traces via OTLP;
- comunicação com OpenTelemetry Collector.

A centralização definitiva da telemetria será realizada durante a integração com Prometheus, Loki e Tempo.

---

## 14 - Integração com o Observability Starter

A instrumentação dos microservices é responsabilidade do:

[diad-observability-starter](https://github.com/diogobackend/diad-observability-starter)

A biblioteca centraliza a implementação técnica da observabilidade nas aplicações Spring Boot.

### Funcionalidades

- AutoConfiguration;
- logging declarativo;
- annotation `@LogExecution`;
- logs textuais;
- logs estruturados JSON;
- mascaramento de dados sensíveis;
- traceId;
- spanId;
- correlationId;
- MDC;
- instrumentação HTTP;
- instrumentação de métricas;
- integração com OpenTelemetry;
- propagação de contexto;
- suporte a aplicações servlet e reativas.

### Dependência

```kotlin
implementation(
    "com.diadsimulation:diad-observability-starter:0.0.1-SNAPSHOT"
)
```

A biblioteca está publicada no GitHub Packages.

### Separação de responsabilidades

```text
diad-observability-starter
    Instrumenta as aplicações.

diad-platform-infra
    Disponibiliza a infraestrutura de observabilidade.
```

O Starter não deverá possuir dependência direta de containers específicos da infraestrutura.

Os endpoints deverão ser configuráveis por ambiente.

### Configuração local validada

Arquivo do Auth Service:

```text
src/main/resources/application.yml
```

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

A configuração acima foi utilizada para validar a exportação de traces no ambiente local.

A probabilidade `1.0` representa amostragem de 100%.

O padrão atual da biblioteca é:

```text
0.1 = 10%
```

Em ambientes produtivos, a amostragem deverá ser dimensionada conforme o volume de requisições, os custos e as necessidades operacionais.

### Qualidade da biblioteca

| Indicador | Resultado |
|---|---|
| Testes automatizados | 328 aprovados |
| Cobertura de instruções | 100% |
| GitHub Packages | Validado |
| Integração com Auth Service | Validada |
| Pipeline do Auth Service | Validado |

Os indicadores correspondem à última validação registrada durante o desenvolvimento da biblioteca.

---

## 15 - Banco de dados

A plataforma utilizará a estratégia:

```text
Database per service
```

Cada microservice deverá possuir responsabilidade sobre seus próprios dados.

Tecnologia inicial:

```text
PostgreSQL
```

A infraestrutura poderá disponibilizar instâncias PostgreSQL compartilhadas no ambiente de desenvolvimento, mantendo bancos, credenciais e responsabilidades logicamente separados.

### Princípios

- isolamento de dados por serviço;
- acesso ao banco pelo serviço proprietário;
- credenciais independentes quando aplicável;
- migrations versionadas;
- utilização de Flyway;
- volumes persistentes;
- ausência de compartilhamento direto de tabelas entre domínios.

As migrations pertencem aos microservices responsáveis pelos respectivos bancos.

O repositório de infraestrutura não deverá concentrar migrations de negócio.

Status: **Pendente de centralização neste repositório.**

---

## 16 - Mensageria

A plataforma utilizará Kafka e RabbitMQ para responsabilidades distintas.

### Apache Kafka

Responsável pela comunicação orientada a eventos.

Exemplos:

```text
CandidateCreated
ApplicationRegistered
ApplicationStarted
ApplicationFinished
AnswerSubmitted
ScoreCalculated
RankingUpdated
PerformanceReportGenerated
PostExamWorkflowCompleted
```

Responsabilidades previstas:

- eventos de domínio;
- comunicação assíncrona;
- integração entre contextos;
- processamento distribuído;
- desacoplamento entre microservices;
- suporte a workflows distribuídos.

### RabbitMQ

Responsável por filas de trabalho e processamento assíncrono.

Exemplos:

```text
SendRegistrationEmail
SendExamReminder
SendResultAvailableNotification
SendPerformanceReport
RetryNotification
ReprocessFailedJob
```

Responsabilidades previstas:

- filas de processamento;
- comunicação;
- notificações;
- retry;
- DLQ;
- reprocessamento.

### Padrões relacionados

```text
Event-driven architecture
Outbox Pattern
Inbox Pattern
Idempotency
Retry
Dead Letter Queue
Saga
Process Manager
```

A infraestrutura disponibilizará os componentes de mensageria.

Os produtores, consumidores e regras de processamento serão implementados pelos microservices.

Status: **Pendente de implementação.**

---

## 17 - Cache

O Redis será utilizado conforme as necessidades da plataforma.

Possíveis aplicações:

- cache de consultas;
- leitura frequente de rankings;
- controle de sessões;
- rate limiting;
- estruturas temporárias;
- operações de baixa latência;
- mecanismos de coordenação quando aplicáveis.

### Princípios

- expiração de dados quando aplicável;
- isolamento de chaves por domínio;
- controle de invalidação;
- ausência de dados sensíveis desnecessários;
- definição explícita da fonte de verdade;
- utilização de cache sem comprometer a consistência das regras de negócio.

Status: **Pendente de implementação.**

---

## 18 - Docker e Docker Compose

Docker será utilizado para containerização dos componentes da infraestrutura.

Docker Compose será utilizado principalmente para desenvolvimento e validação local integrada.

### Configuração atual

Arquivo:

```text
docker-compose.yml
```

```yaml
name: diad-platform-infra

services:
  otel-collector:
    image: otel/opentelemetry-collector-contrib:0.144.0
    container_name: diad-otel-collector
    restart: unless-stopped
    command:
      - "--config=/etc/otelcol-contrib/config.yaml"
    volumes:
      - ./observability/otel-collector/config.yml:/etc/otelcol-contrib/config.yaml:ro
    ports:
      - "127.0.0.1:4317:4317"
      - "127.0.0.1:4318:4318"
    networks:
      - diad-network

networks:
  diad-network:
    name: diad-network
    driver: bridge
```

### Rede compartilhada

```text
diad-network
```

Essa rede permitirá a comunicação entre os containers da infraestrutura.

Novos componentes serão adicionados progressivamente.

Os microservices poderão ser executados localmente pelo IntelliJ ou em containers Docker.

---

## 19 - Kubernetes

Kubernetes será utilizado em uma etapa posterior para orquestração dos componentes e microservices.

### Recursos previstos

```text
Deployment
StatefulSet
Service
ConfigMap
Secret
Ingress
PersistentVolumeClaim
HorizontalPodAutoscaler
ServiceAccount
NetworkPolicy
```

### Objetivos

- escalabilidade horizontal;
- gerenciamento de containers;
- isolamento de componentes;
- configuração declarativa;
- gerenciamento de recursos;
- recuperação de aplicações;
- atualizações controladas;
- health checks;
- gerenciamento de configurações;
- gerenciamento de secrets.

### Health checks previstos

```text
Liveness Probe
Readiness Probe
Startup Probe
```

A estratégia Kubernetes será definida após a consolidação dos ambientes locais e conforme os requisitos de disponibilidade de cada componente.

Status: **Pendente de implementação.**

---

## 20 - Redes e portas

### Rede atual

| Rede | Driver |
|---|---|
| diad-network | bridge |

### Portas

| Componente | Porta | Status |
|---|---:|---|
| OpenTelemetry Collector gRPC | 4317 | Configurada |
| OpenTelemetry Collector HTTP | 4318 | Configurada |
| Grafana | 3000 | Planejada |
| Prometheus | 9090 | Planejada |
| Loki | 3100 | Planejada |
| Tempo HTTP | 3200 | Planejada |
| PostgreSQL | 5432 | Planejada |
| Kafka | 9092 | Planejada |
| RabbitMQ AMQP | 5672 | Planejada |
| RabbitMQ Management | 15672 | Planejada |
| Redis | 6379 | Planejada |

As portas planejadas representam referências iniciais e poderão ser ajustadas para evitar conflitos.

Nem todas as portas precisarão ser expostas ao host.

A comunicação interna entre containers deverá utilizar os nomes dos serviços na rede Docker.

### Aplicações executadas localmente

```text
http://localhost:4318
```

### Aplicações executadas em containers da mesma rede

```text
http://otel-collector:4318
```

O endereço utilizado dependerá do ambiente de execução.

---

## 21 - Execução local

### Pré-requisitos

- Git;
- Docker;
- Docker Compose;
- Docker Desktop, quando utilizado Windows ou macOS;
- terminal;
- IntelliJ IDEA ou Visual Studio Code.

Para executar o Auth Service localmente, também serão necessários os pré-requisitos definidos no próprio repositório do serviço.

### Clonar o repositório

```bash
git clone https://github.com/diogobackend/diad-platform-infra.git
```

Acessar o diretório:

```bash
cd diad-platform-infra
```

### Validar a configuração

```bash
docker compose config
```

### Iniciar a infraestrutura

```bash
docker compose up -d
```

### Verificar os containers

```bash
docker compose ps
```

Resultado esperado no estágio atual:

```text
diad-otel-collector    Up
```

### Consultar os logs

```bash
docker compose logs --tail=50 otel-collector
```

Mensagem esperada:

```text
Everything is ready. Begin running and processing data.
```

### Validar integração com Auth Service

1. Iniciar a infraestrutura.
2. Iniciar o Auth Service.
3. Realizar uma requisição de autenticação.
4. Consultar os logs do OpenTelemetry Collector.
5. Verificar o recebimento de métricas e traces.

No PowerShell:

```powershell
docker compose logs --tail=100 otel-collector | Select-String "metrics"
```

```powershell
docker compose logs --tail=100 otel-collector | Select-String "traces"
```

A exportação pode ocorrer em lotes, de acordo com os intervalos configurados.

### Resultados já obtidos

```text
Metrics recebidas
61 métricas
91 pontos de dados
```

```text
Traces recebidos
5 spans
```

Os valores representam uma execução de validação e poderão variar conforme as requisições e instrumentações habilitadas.

---

## 22 - Comandos úteis

### Iniciar containers

```bash
docker compose up -d
```

### Parar containers

```bash
docker compose stop
```

### Reiniciar containers

```bash
docker compose restart
```

### Listar containers

```bash
docker compose ps
```

### Visualizar logs

```bash
docker compose logs
```

### Acompanhar logs em tempo real

```bash
docker compose logs -f
```

### Acompanhar logs do Collector

```bash
docker compose logs -f otel-collector
```

### Visualizar últimas linhas

```bash
docker compose logs --tail=100 otel-collector
```

### Recriar containers

```bash
docker compose up -d --force-recreate
```

### Remover containers e redes gerenciadas pelo Compose

```bash
docker compose down
```

### Verificar consumo de recursos

```bash
docker stats
```

### Listar redes Docker

```bash
docker network ls
```

### Inspecionar rede

```bash
docker network inspect diad-network
```

---

## 23 - Segurança

A infraestrutura deverá seguir o princípio de segurança por padrão.

### Diretrizes

- não versionar credenciais;
- não versionar tokens;
- não versionar arquivos `.env` com valores sensíveis;
- utilizar variáveis de ambiente;
- utilizar secrets em pipelines;
- restringir exposição de portas;
- limitar acessos à infraestrutura;
- utilizar autenticação quando aplicável;
- utilizar TLS em ambientes que exigirem comunicação protegida;
- evitar armazenamento desnecessário de dados pessoais;
- aplicar controle de acesso aos dashboards;
- revisar dependências e imagens Docker;
- utilizar versões explícitas das imagens;
- aplicar políticas de retenção de telemetria.

### Exposição local

Atualmente, as portas do OpenTelemetry Collector estão vinculadas ao endereço:

```text
127.0.0.1
```

Isso restringe o acesso pelas portas publicadas ao próprio host.

Os containers conectados à rede Docker também poderão acessar os receptores internamente.

A configuração atual é destinada ao desenvolvimento local e não deverá ser considerada pronta para exposição pública.

### Mascaramento de dados sensíveis

O mascaramento nas aplicações será realizado principalmente pelo `diad-observability-starter`.

Exemplos:

```text
password: [REDACTED]
accessToken: [REDACTED]
refreshToken: [REDACTED]
CPF: [REDACTED]
```

O mascaramento deverá ser validado continuamente, considerando os dados manipulados por cada serviço.

A infraestrutura não deverá ser utilizada como justificativa para registrar informações sensíveis indiscriminadamente.

---

## 24 - Persistência de dados

Os componentes que armazenam informações deverão utilizar estratégias adequadas de persistência.

Exemplos:

```text
PostgreSQL
Prometheus
Grafana
Loki
Tempo
Kafka
RabbitMQ
Redis
```

A estratégia será definida individualmente para cada componente.

### Objetivos

- preservar dados após reinicializações;
- evitar perda de configurações;
- permitir recuperação;
- controlar armazenamento;
- configurar retenção;
- facilitar backup quando necessário;
- permitir evolução dos ambientes.

### Diretrizes

- utilização de volumes persistentes;
- separação entre configuração e dados;
- versionamento apenas de configurações;
- controle de crescimento do armazenamento;
- políticas de retenção adequadas ao ambiente.

Atualmente, o OpenTelemetry Collector utiliza o exporter debug e não realiza armazenamento permanente da telemetria recebida.

---

## 25 - Escalabilidade e disponibilidade

A infraestrutura será preparada incrementalmente para suportar o crescimento da plataforma.

### Estratégias previstas

- escalabilidade horizontal;
- balanceamento de carga;
- isolamento de componentes;
- processamento assíncrono;
- controle de recursos;
- configuração de limites;
- recuperação automática;
- monitoramento de saturação;
- retenção configurável;
- amostragem de traces;
- controle de cardinalidade das métricas.

O dimensionamento será realizado conforme:

```text
Volume de usuários
Volume de requisições
Volume de eventos
Volume de logs
Volume de métricas
Volume de traces
Requisitos de disponibilidade
```

A infraestrutura local não representa, necessariamente, a arquitetura definitiva de produção.

---

## 26 - Integração contínua

GitHub Actions será utilizado para validar alterações na infraestrutura.

### Validações previstas

- validação de arquivos YAML;
- validação do Docker Compose;
- validação das configurações dos componentes;
- inicialização dos containers;
- verificação de disponibilidade;
- testes de integração;
- validação de manifests Kubernetes;
- análise de segurança.

O pipeline não deverá expor tokens, senhas ou credenciais.

A implementação será realizada após a consolidação inicial dos componentes.

Status: **Pendente de implementação neste repositório.**

---

## 27 - Roadmap de desenvolvimento

### Fase 1 - Fundação da infraestrutura

- [x] Criar repositório
- [x] Configurar Git
- [x] Criar `.gitignore`
- [x] Criar Docker Compose
- [x] Configurar rede compartilhada
- [x] Criar estrutura de observabilidade
- [x] Inicializar OpenTelemetry Collector

### Fase 2 - OpenTelemetry Collector

- [x] Configurar OTLP gRPC
- [x] Configurar OTLP HTTP
- [x] Configurar batch processor
- [x] Configurar exporter debug
- [x] Configurar pipeline de métricas
- [x] Configurar pipeline de traces
- [x] Configurar pipeline receptor de logs
- [x] Integrar Auth Service
- [x] Validar recebimento de métricas
- [x] Validar recebimento de traces
- [ ] Validar recebimento de logs das aplicações
- [ ] Configurar exporters definitivos

### Fase 3 - Prometheus

- [ ] Adicionar container
- [ ] Criar configuração
- [ ] Configurar armazenamento
- [ ] Definir estratégia de coleta
- [ ] Integrar OpenTelemetry Collector quando aplicável
- [ ] Integrar Auth Service
- [ ] Validar métricas
- [ ] Validar consultas PromQL

### Fase 4 - Grafana

- [ ] Adicionar container
- [ ] Configurar persistência
- [ ] Configurar datasource Prometheus
- [ ] Configurar provisionamento
- [ ] Criar dashboards iniciais
- [ ] Criar dashboard HTTP
- [ ] Criar dashboard JVM
- [ ] Criar dashboard de disponibilidade

### Fase 5 - Loki

- [ ] Adicionar container
- [ ] Configurar armazenamento
- [ ] Definir estratégia de coleta de logs
- [ ] Integrar aplicações
- [ ] Integrar Grafana
- [ ] Validar consultas LogQL
- [ ] Validar correlação por traceId
- [ ] Configurar retenção

### Fase 6 - Tempo

- [ ] Adicionar container
- [ ] Configurar armazenamento
- [ ] Integrar OpenTelemetry Collector
- [ ] Integrar Grafana
- [ ] Validar armazenamento de traces
- [ ] Validar consulta de traces
- [ ] Validar correlação entre logs e traces
- [ ] Configurar retenção

### Fase 7 - Validação integrada de observabilidade

- [ ] Validar logs centralizados
- [ ] Validar métricas armazenadas
- [ ] Validar traces armazenados
- [ ] Validar dashboards
- [ ] Validar correlação entre sinais
- [ ] Validar consumo de recursos
- [ ] Validar configuração de alertas
- [ ] Validar segurança
- [ ] Validar persistência

### Fase 8 - Banco de dados

- [ ] Configurar PostgreSQL
- [ ] Configurar volumes persistentes
- [ ] Configurar isolamento dos bancos
- [ ] Configurar credenciais
- [ ] Validar integração com microservices

### Fase 9 - Mensageria

- [ ] Configurar Kafka
- [ ] Configurar persistência
- [ ] Validar comunicação por eventos
- [ ] Configurar RabbitMQ
- [ ] Validar filas
- [ ] Validar retry
- [ ] Validar DLQ
- [ ] Configurar monitoramento de mensageria

### Fase 10 - Cache

- [ ] Configurar Redis
- [ ] Configurar segurança
- [ ] Configurar persistência quando aplicável
- [ ] Validar integração com microservices

### Fase 11 - Kubernetes

- [ ] Definir estrutura dos manifests
- [ ] Configurar Deployments
- [ ] Configurar StatefulSets
- [ ] Configurar Services
- [ ] Configurar ConfigMaps
- [ ] Configurar Secrets
- [ ] Configurar volumes persistentes
- [ ] Configurar health checks
- [ ] Configurar escalabilidade
- [ ] Configurar políticas de rede

### Fase 12 - CI/CD e consolidação

- [ ] Configurar GitHub Actions
- [ ] Automatizar validação das configurações
- [ ] Automatizar testes de infraestrutura
- [ ] Realizar testes de carga
- [ ] Realizar testes de disponibilidade
- [ ] Realizar testes de recuperação
- [ ] Realizar hardening de segurança
- [ ] Consolidar documentação

A ordem poderá ser ajustada conforme as necessidades técnicas dos microservices.

---

## 28 - Status atual

### Componentes

| Componente | Status |
|---|---|
| Repositório GitHub | Concluído |
| Docker Compose inicial | Concluído |
| Rede Docker | Concluída |
| OpenTelemetry Collector | Operacional |
| Recepção de métricas | Validada |
| Recepção de traces | Validada |
| Recepção de logs das aplicações | Pendente |
| Integração com Auth Service | Validada para métricas e traces |
| Prometheus | Pendente |
| Grafana | Pendente |
| Loki | Pendente |
| Tempo | Pendente |
| PostgreSQL centralizado | Pendente |
| Kafka | Pendente |
| RabbitMQ | Pendente |
| Redis | Pendente |
| Kubernetes | Pendente |
| GitHub Actions | Pendente |

### Estado atual da integração

```mermaid
flowchart LR
    A[diad-auth-service] --> B[diad-observability-starter]
    B -->|Metrics| C[OpenTelemetry Collector]
    B -->|Traces| C
    C --> D[Debug Exporter]

    style A fill:#166534,color:#ffffff
    style B fill:#166534,color:#ffffff
    style C fill:#166534,color:#ffffff
    style D fill:#166534,color:#ffffff
```

A comunicação entre o Auth Service e o OpenTelemetry Collector está funcional.

O armazenamento permanente e a visualização centralizada da telemetria ainda serão implementados.

### Próxima etapa

```text
Integração com Prometheus
```

---

## 29 - Repositórios relacionados

| Repositório | Responsabilidade |
|---|---|
| [diad-auth-service](https://github.com/diogobackend/dia-d-auth-service) | Autenticação e autorização |
| [diad-observability-starter](https://github.com/diogobackend/diad-observability-starter) | Instrumentação compartilhada de observabilidade |
| [diad-platform-infra](https://github.com/diogobackend/diad-platform-infra) | Infraestrutura compartilhada |
| `diad-config-server` | Configuração centralizada |
| `diad-shared-contracts` | Contratos compartilhados |
| `diad-api-gateway` | Entrada única e roteamento |
| `diad-candidate-service` | Cadastro e perfil do candidato |
| `diad-exam-service` | Estrutura e políticas das provas |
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

---

## Princípios do projeto

```text
infraestrutura como código
configuração declarativa
segurança por padrão
observabilidade centralizada
baixo acoplamento
responsabilidade única
isolamento de componentes
versionamento de configurações
ambientes reproduzíveis
ausência de credenciais no código
escalabilidade horizontal
persistência adequada
monitoramento contínuo
desenvolvimento incremental
```

---

**Dia D Simulation Platform**

> Viva o dia antes dele chegar.
