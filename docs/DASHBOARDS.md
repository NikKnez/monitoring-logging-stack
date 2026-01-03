# Dashboard Guide

## Pre-configured Dashboards

### Node Exporter Dashboard

Monitors system metrics:
- CPU usage (per core and total)
- Memory usage and swap
- Disk I/O and space
- Network traffic
- Load average
- Process counts

**Access**: Grafana > Dashboards > Node Exporter

### Application Dashboard

Monitors application metrics:
- Request rate (requests/second)
- Error rate (%)
- Response time (p50, p95, p99)
- Active connections
- Database query time

## Creating Custom Dashboards

### 1. Add Panel
```
Grafana > Create > Dashboard > Add Panel
```

### 2. Select Data Source

Choose Prometheus or Loki

### 3. Write Query

**PromQL examples**:
```
# CPU usage
100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Memory usage
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100

# Request rate
rate(http_requests_total[5m])
```

**LogQL examples**:
```
# All logs from a job
{job="varlogs"}

# Error logs
{job="varlogs"} |= "error"

# Count errors per minute
rate({job="varlogs"} |= "error"[1m])
```

### 4. Customize Visualization

- Graph, Gauge, Table, Stat
- Thresholds and colors
- Units and decimals
- Legends and tooltips

### 5. Save Dashboard

Give it a meaningful name and folder location.

## Dashboard Best Practices

1. Group related metrics
2. Use consistent time ranges
3. Add meaningful titles and descriptions
4. Set appropriate refresh intervals
5. Use variables for flexibility
6. Include alerts when relevant
7. Test with different time ranges
8. Consider mobile viewing
