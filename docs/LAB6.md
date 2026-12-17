# Lab 6 - Observability, Alerting and Dashboards

## Objective

Implement real-time application and infrastructure monitoring
using Prometheus, Grafana, Node Exporter and cAdvisor.

## Technology Stack

- Prometheus v2.55.1
- Grafana 11.3.0
- Node Exporter v1.8.2
- cAdvisor v0.49.1
- Docker Compose
- PromQL

## Directory Structure

monitoring/
    docker-compose.yml
    prometheus.yml
    alerts.yml
    grafana/
        provisioning/
            datasources/
                prometheus.yml
            dashboards/
                dashboards.yml
        dashboards/
            taskflow-dashboard.json

## Monitoring Architecture

TaskFlow Backend -> Prometheus -> Grafana
Node Exporter    -> Prometheus
cAdvisor         -> Prometheus
Prometheus       -> Alert Rules

Prometheus connects to both the existing application network
and the dedicated monitoring network.

The backend remains accessible internally without publishing
its application port directly to the host.

## Service Endpoints

| Service | Endpoint |
|---------|----------|
| Prometheus | http://127.0.0.1:9090 |
| Grafana | http://127.0.0.1:3000 |
| Node Exporter | http://127.0.0.1:9100 |
| cAdvisor | http://127.0.0.1:8085 |

## Prometheus Configuration

Scrape interval: 5 seconds
Evaluation interval: 5 seconds
Data retention: 24 hours

Configured scrape targets:

- prometheus:9090
- backend:3000
- node-exporter:9100
- cadvisor:8080

All four targets were observed in the UP state.

## Application Metrics

The existing TaskFlow backend exposes metrics at /metrics.

Available metrics include:

- http_requests_total
- http_request_duration_seconds_bucket
- http_request_duration_seconds_sum
- http_request_duration_seconds_count

No backend source modification was required.

## Alert Rules

### HighResponseLatency

Triggers when P95 response latency exceeds 500 milliseconds
for 30 seconds.

Severity: warning

### BackendDown

Triggers when the backend scrape target remains unavailable
for 15 seconds.

Severity: critical

### HighHTTPErrorRate

Triggers when the HTTP 5xx error rate exceeds 5 percent
for 30 seconds.

Severity: warning

All three alert rules passed promtool validation.

## Grafana Dashboard

Dashboard name: TaskFlow Observability Dashboard
Dashboard UID: taskflow-observability
Datasource UID: taskflow-prometheus
Refresh interval: 5 seconds

The dashboard is automatically provisioned using JSON
and Grafana provisioning configuration.

Dashboard panels:

1. HTTP Request Throughput
2. P95 Response Latency
3. HTTP Error Rate
4. Host CPU Utilization
5. Host Memory Utilization
6. Backend Availability

All six panels contain PromQL expressions.

## Incident Simulation Procedure

Generate application traffic using repeated HTTP requests.

Stop the TaskFlow backend temporarily:

    docker compose stop backend

Wait for the BackendDown alert to enter the firing state.

Inspect alerts at:

    http://127.0.0.1:9090/alerts

Restore the backend:

    docker compose start backend

Verify application recovery:

    curl.exe http://127.0.0.1/health

Expected response:

    {"status":"ok","postgres":"ok","redis":"ok"}

## Configuration Validation

    docker compose -f monitoring/docker-compose.yml config --quiet

Prometheus configuration validation:

    docker compose -f monitoring/docker-compose.yml run --rm --no-deps --entrypoint /bin/promtool prometheus check config /etc/prometheus/prometheus.yml

Alert rule validation:

    docker compose -f monitoring/docker-compose.yml run --rm --no-deps --entrypoint /bin/promtool prometheus check rules /etc/prometheus/alerts.yml

Results:

- Docker Compose configuration valid.
- Prometheus configuration valid.
- Three alert rules valid.

## Deployment

    docker compose -f monitoring/docker-compose.yml pull

    docker compose -f monitoring/docker-compose.yml up -d

    docker compose -f monitoring/docker-compose.yml ps

All four monitoring containers started successfully.

## Health Verification

Prometheus health:

    curl.exe http://127.0.0.1:9090/-/healthy

Prometheus readiness:

    curl.exe http://127.0.0.1:9090/-/ready

Grafana health:

    curl.exe http://127.0.0.1:3000/api/health

Observed results:

- Prometheus Server is Healthy.
- Prometheus Server is Ready.
- Grafana database status: ok.

## Resource Utilization

Observed monitoring container memory consumption:

| Container | Memory |
|-----------|--------|
| Grafana | 63.47 MiB |
| Prometheus | 41.14 MiB |
| cAdvisor | 32.86 MiB |
| Node Exporter | 9.547 MiB |
| Total | Approximately 147 MiB |

## Troubleshooting and Limitations

cAdvisor reported warnings related to Docker storage layer
identification in the Docker Desktop environment.

The cAdvisor scrape endpoint remained UP, but this alone
does not guarantee complete per-container metric coverage.

Node Exporter reports Linux environment metrics rather than
native Windows host metrics.

## Security

- Monitoring ports are bound to localhost.
- Application backend remains on the internal Docker network.
- Configuration files are mounted read-only.
- Grafana uses local demonstration credentials.
- Grafana signup is disabled.
- cAdvisor privileged access is limited to this lab environment.
- Production deployments require stronger authentication,
  TLS and a review of exporter permissions.

## Official Verification

    bash verify.sh -c verify.env --suite lab6

Run ID: ssed-verify-20261217-171946

| Test Case | Description | Score |
|-----------|-------------|-------|
| TC6.1 | Prometheus health and scrape targets | 3/3 |
| TC6.2 | Live PromQL telemetry | 3/3 |
| TC6.3 | Alert rules | 4/4 |
| TC6.4 | Grafana health and datasource | 3/3 |
| TC6.5 | Custom dashboard panels | 4/4 |
| Total | All tests passed | 17/17 |

Passed: 5
Failed: 0
Skipped: 0
Score: 100 percent

## Written Questions

### What is observability?

Observability is the ability to understand the internal
state of a system using its external outputs, such as
metrics, logs and traces.

### What is Prometheus?

Prometheus is a monitoring and time-series database system
that collects metrics from configured scrape targets.

### What is Grafana?

Grafana is a visualization platform used to display
metrics through interactive dashboards.

### What is PromQL?

PromQL is the Prometheus Query Language used to retrieve,
filter, aggregate and analyze time-series metrics.

### What is the difference between pull and push monitoring?

In pull monitoring, the monitoring server periodically
requests metrics from target services.

In push monitoring, services send metrics to a collector.

Prometheus primarily uses the pull model.

### What is Node Exporter?

Node Exporter exposes operating system metrics such as
CPU, memory, filesystem and network statistics.

### What is cAdvisor?

cAdvisor collects resource usage and performance metrics
from containers.

### What is P95 latency?

P95 latency is the response time below which approximately
95 percent of observed requests are completed.

### What are the three alert states?

Inactive: The alert condition is not satisfied.

Pending: The condition is satisfied but has not yet
remained true for the configured duration.

Firing: The condition has remained true for the
configured duration.

### What is the difference between monitoring and alerting?

Monitoring continuously collects and analyzes system metrics.

Alerting identifies predefined abnormal conditions and
signals that investigation or corrective action is needed.

## Conclusion

The TaskFlow monitoring stack was successfully implemented
and officially verified with a score of 17 out of 17.

## Additional Official Written Questions

### Differentiate between Prometheus and Grafana.

Prometheus collects, stores and queries time-series
metrics. It also evaluates alert rules.

Grafana retrieves metrics from Prometheus and presents
them through interactive dashboards.

Prometheus is responsible for metric collection and
analysis, while Grafana primarily handles visualization.

### Explain how metrics, alerts and dashboards work together.

Metrics provide measurable information about application
performance, availability and resource utilization.

Alert rules continuously evaluate these metrics against
configured thresholds to detect abnormal conditions.

Dashboards visualize current and historical metrics,
helping engineers identify the cause of slow responses
and intermittent failures.

Together, they support detection, investigation and
recovery from production incidents.

External alert notifications require a configured
notification mechanism such as Alertmanager.
