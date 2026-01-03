# Monitoring, Logging, and Alerting Stack

Complete monitoring and observability solution using Prometheus, Grafana, Loki, and Alertmanager. Production-ready stack for infrastructure and application monitoring.

## Architecture
```
Applications & Servers
    |
    +---> Node Exporter (metrics)
    |
    +---> Promtail (logs)
    |
    v
Prometheus (metrics storage)
    |
    v
Alertmanager (alerts)
    |
    v
Grafana (visualization)
    ^
    |
Loki (log aggregation)
```

## Components

**Prometheus**: Metrics collection and storage
- Time-series database
- Pull-based metric collection
- PromQL query language
- Alert rule evaluation

**Grafana**: Visualization and dashboards
- Custom dashboards
- Multiple data source support
- Alert visualization
- User management

**Loki**: Log aggregation
- Like Prometheus, but for logs
- Label-based indexing
- LogQL query language
- Low resource usage

**Alertmanager**: Alert routing and management
- Alert deduplication
- Grouping and routing
- Silencing and inhibition
- Multiple notification channels

**Node Exporter**: System metrics
- CPU, memory, disk metrics
- Network statistics
- Process monitoring
- Custom metrics

**Promtail**: Log shipping
- Tails log files
- Sends to Loki
- Label extraction
- Pipeline processing

## Features

- Complete observability stack
- Docker Compose deployment
- Pre-configured dashboards
- Sample alert rules
- Multi-environment support
- Persistent storage
- Authentication enabled
- Health checks for all services

## Prerequisites

- Docker 20.10+
- Docker Compose 2.0+
- 4GB RAM minimum
- 20GB disk space

## Quick Start

### 1. Clone Repository
```bash
git clone https://github.com/NikKnez/monitoring-logging-stack.git
cd monitoring-logging-stack
```

### 2. Start Stack
```bash
docker-compose up -d
```

### 3. Access Services

- Grafana: http://localhost:3000 (admin/admin)
- Prometheus: http://localhost:9090
- Alertmanager: http://localhost:9093
- Loki: http://localhost:3100

### 4. Import Dashboards

Dashboards are automatically provisioned on startup.

## Repository Structure
```
.
├── prometheus/
│   ├── prometheus.yml       # Main config
│   ├── rules/
│   │   ├── node-alerts.yml
│   │   └── app-alerts.yml
│   └── targets/
│       └── targets.yml
├── grafana/
│   ├── datasources/
│   │   └── datasources.yml
│   └── dashboards/
│       ├── node-exporter.json
│       └── application.json
├── loki/
│   └── loki-config.yml
├── promtail/
│   └── promtail-config.yml
├── alertmanager/
│   └── alertmanager.yml
├── docker-compose.yml
├── scripts/
│   ├── backup.sh
│   ├── restore.sh
│   └── health-check.sh
└── docs/
    ├── DASHBOARDS.md
    ├── ALERTS.md
    └── QUERIES.md
```

## Configuration

### Prometheus Targets

Edit `prometheus/targets/targets.yml`:
```yaml
- targets:
    - 'node-exporter:9100'
    - 'your-app:8080'
```

### Alert Rules

Add custom alerts in `prometheus/rules/`:
```yaml
groups:
  - name: example
    rules:
      - alert: HighCPU
        expr: node_cpu_seconds_total > 80
        for: 5m
        annotations:
          summary: "High CPU usage"
```

### Alertmanager Notifications

Edit `alertmanager/alertmanager.yml`:
```yaml
receivers:
  - name: 'email'
    email_configs:
      - to: 'alerts@example.com'
```

## Usage

### View Metrics
```bash
# Prometheus UI
open http://localhost:9090

# Example queries
rate(node_cpu_seconds_total[5m])
node_memory_MemAvailable_bytes
```

### View Logs
```bash
# Grafana Explore
open http://localhost:3000/explore

# Example LogQL
{job="varlogs"}
{job="varlogs"} |= "error"
```

### Create Dashboard

1. Login to Grafana
2. Create > Dashboard
3. Add Panel
4. Select Prometheus data source
5. Enter PromQL query
6. Save dashboard

### Test Alerts
```bash
# Trigger test alert
curl -X POST http://localhost:9093/api/v1/alerts \
  -H "Content-Type: application/json" \
  -d '[{"labels":{"alertname":"test","severity":"warning"}}]'
```

## Monitoring Your Applications

### Adding Application Metrics

1. Instrument your application with Prometheus client library
2. Expose metrics endpoint (e.g., /metrics)
3. Add target to Prometheus configuration
4. Create dashboard in Grafana

Example (Python Flask):
```python
from prometheus_client import Counter, generate_latest

requests_total = Counter('requests_total', 'Total requests')

@app.route('/metrics')
def metrics():
    return generate_latest()
```

### Adding Application Logs

1. Configure Promtail to tail your log files
2. Add labels for filtering
3. Query logs in Grafana Explore
4. Create log-based alerts

## Pre-configured Dashboards

### Node Exporter Dashboard
- CPU usage and load
- Memory utilization
- Disk I/O and space
- Network traffic
- System uptime

### Application Dashboard
- Request rate
- Error rate
- Response time (latency)
- Active connections
- Custom metrics

## Alert Rules

### System Alerts
- High CPU usage (>80% for 5 minutes)
- Low memory (>90% used)
- Low disk space (>85% used)
- Service down
- High load average

### Application Alerts
- High error rate (>5% for 5 minutes)
- Slow response time (>500ms p95)
- High request rate
- Database connection failures
- Queue depth exceeded

## Backup and Restore

### Backup
```bash
./scripts/backup.sh
```

Creates backup of:
- Prometheus data
- Grafana dashboards
- Alert configurations
- Loki data

### Restore
```bash
./scripts/restore.sh backup-20250103.tar.gz
```

## Performance Tuning

### Prometheus
```yaml
# Adjust retention
storage:
  tsdb:
    retention.time: 15d
    retention.size: 10GB
```

### Loki
```yaml
# Adjust chunk size and retention
limits_config:
  retention_period: 744h  # 31 days
```

### Grafana

- Enable query caching
- Limit dashboard refresh intervals
- Use recording rules for complex queries

## Security

- Change default passwords
- Enable authentication
- Use HTTPS in production
- Restrict network access
- Regularly update images
- Implement RBAC in Grafana

## Troubleshooting

### Prometheus Not Scraping
```bash
# Check targets
curl http://localhost:9090/api/v1/targets

# Check config
docker-compose exec prometheus promtool check config /etc/prometheus/prometheus.yml
```

### Grafana Dashboard Not Loading
```bash
# Check logs
docker-compose logs grafana

# Verify data source
curl http://localhost:3000/api/datasources
```

### Loki Not Receiving Logs
```bash
# Check Promtail
docker-compose logs promtail

# Test Loki API
curl http://localhost:3100/ready
```

### Alerts Not Firing
```bash
# Check alert rules
curl http://localhost:9090/api/v1/rules

# Check Alertmanager
curl http://localhost:9093/api/v1/alerts
```

## Scaling

### High Availability

- Run multiple Prometheus instances
- Use Thanos for long-term storage
- Deploy Loki in microservices mode
- Load balance Grafana

### Performance

- Use recording rules
- Adjust scrape intervals
- Implement metric relabeling
- Use downsampling for old data

## Integration

### AWS CloudWatch

Export CloudWatch metrics to Prometheus using cloudwatch-exporter.

### Kubernetes

Deploy using Helm charts for production Kubernetes monitoring.

### CI/CD

Integrate alerts with deployment pipelines for automated rollback.

## Maintenance

### Daily

- Review dashboard anomalies
- Check alert state
- Verify backups

### Weekly

- Review alert rules effectiveness
- Update dashboards
- Clean up old data

### Monthly

- Update Docker images
- Review retention policies
- Audit access logs
- Performance tuning

## Cost Optimization

- Adjust retention periods
- Use recording rules for expensive queries
- Implement metric relabeling to reduce cardinality
- Use appropriate scrape intervals

## Best Practices

1. Start with system metrics, add application metrics later
2. Use meaningful metric and label names
3. Don't over-alert (avoid alert fatigue)
4. Document dashboard purposes
5. Version control all configurations
6. Test alert rules before production
7. Implement gradual rollout for config changes
8. Use templating for similar dashboards
9. Regularly review and cleanup unused metrics
10. Train team on query languages (PromQL, LogQL)

## License

MIT License

## Author

*Nikola Knezevic*
- AWS Certified Cloud Practitioner
- GitHub: [@NikKnez](https://github.com/NikKnez)
- LinkedIn: [Nikola Knezevic](https://linkedin.com/in/nikola-knezevic-devops)

## References

- Prometheus Documentation
- Grafana Documentation
- Loki Documentation
- Observability Best Practices
