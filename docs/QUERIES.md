# Query Examples

## PromQL Queries

### CPU Metrics
```promql
# Current CPU usage per core
100 - (rate(node_cpu_seconds_total{mode="idle"}[5m]) * 100)

# Average CPU usage
100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# CPU usage by mode
rate(node_cpu_seconds_total[5m])
'''


### Memory Metrics
```promql
# Memory usage percentage
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100

# Available memory in GB
node_memory_MemAvailable_bytes / 1024 / 1024 / 1024

# Swap usage
node_memory_SwapTotal_bytes - node_memory_SwapFree_bytes
```

### Disk Metrics
```promql
# Disk usage percentage
(1 - (node_filesystem_avail_bytes / node_filesystem_size_bytes)) * 100

# Disk I/O rate
rate(node_disk_read_bytes_total[5m])
rate(node_disk_written_bytes_total[5m])

# Disk IOPS
rate(node_disk_reads_completed_total[5m])
rate(node_disk_writes_completed_total[5m])
```

### Network Metrics
```promql
# Network receive rate (bytes/sec)
rate(node_network_receive_bytes_total[5m])

# Network transmit rate
rate(node_network_transmit_bytes_total[5m])

# Network errors
rate(node_network_receive_errs_total[5m])
```

### Application Metrics
```promql
# Request rate
rate(http_requests_total[5m])

# Error rate percentage
rate(http_requests_total{status=~"5.."}[5m]) / rate(http_requests_total[5m]) * 100

# p95 response time
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Request count by status
sum by(status) (http_requests_total)
```

## LogQL Queries

### Basic Queries
```logql
# All logs from a job
{job="varlogs"}

# Logs containing "error"
{job="varlogs"} |= "error"

# Logs NOT containing "info"
{job="varlogs"} != "info"

# Regex match
{job="varlogs"} |~ "error|fatal"
```

### Aggregations
```logql
# Count logs per minute
rate({job="varlogs"}[1m])

# Count errors per minute
rate({job="varlogs"} |= "error"[1m])

# Top 10 error messages
topk(10, sum by(message) (rate({job="varlogs"} |= "error"[5m])))
```

### Filtering and Parsing
```logql
# Parse JSON logs
{job="app"} | json | status="500"

# Extract field
{job="app"} | json | line_format "{{.level}}: {{.message}}"

# Filter by parsed field
{job="app"} | json | level="error" | duration > 1000
```

## Advanced Queries

### Combining Metrics
```promql
# CPU to memory ratio
(100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)) / 
((1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100)
```

### Recording Rules
```yaml
# Pre-calculate expensive queries
groups:
  - name: example
    interval: 30s
    rules:
      - record: instance:node_cpu:rate5m
        expr: 100 - (avg by(instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

Use in queries:
```promql
instance:node_cpu:rate5m
```
