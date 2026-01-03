# Alert Configuration Guide

## Alert Rule Structure
```yaml
groups:
  - name: group-name
    interval: 30s
    rules:
      - alert: AlertName
        expr: promql_expression > threshold
        for: duration
        labels:
          severity: warning|critical
        annotations:
          summary: "Brief description"
          description: "Detailed description with {{ $value }}"
```

## Severity Levels

**critical**: Immediate action required
- Service outages
- Data loss risks
- Security breaches

**warning**: Investigation needed soon
- Performance degradation
- Resource constraints
- Potential issues

**info**: Informational only
- Deployment notifications
- Scheduled maintenance
- Configuration changes

## Writing Alert Rules

### Good Alert Rules
```yaml
# Specific and actionable
- alert: HighDiskUsage
  expr: (1 - (node_filesystem_avail_bytes / node_filesystem_size_bytes)) * 100 > 90
  for: 10m
  annotations:
    summary: "Disk almost full on {{ $labels.instance }}"
    description: "Run: df -h to investigate"
```

### Bad Alert Rules
```yaml
# Too vague
- alert: Problem
  expr: something_wrong == 1
  # No clear action to take
```

## Testing Alerts

### Manual Test
```bash
# Trigger test alert
curl -X POST http://localhost:9093/api/v1/alerts \
  -H "Content-Type: application/json" \
  -d '[{
    "labels": {
      "alertname": "TestAlert",
      "severity": "warning"
    },
    "annotations": {
      "summary": "This is a test"
    }
  }]'
```

### Check Alert State
```bash
# View active alerts
curl http://localhost:9090/api/v1/alerts

# View alert rules
curl http://localhost:9090/api/v1/rules
```

## Notification Channels

### Slack
```yaml
receivers:
  - name: 'slack'
    slack_configs:
      - api_url: 'https://hooks.slack.com/services/XXX'
        channel: '#alerts'
        title: '{{ .GroupLabels.alertname }}'
        text: '{{ range .Alerts }}{{ .Annotations.description }}{{ end }}'
```

### Email
```yaml
receivers:
  - name: 'email'
    email_configs:
      - to: 'team@example.com'
        from: 'alertmanager@example.com'
        smarthost: 'smtp.example.com:587'
        auth_username: 'user'
        auth_password: 'pass'
```

### Webhook
```yaml
receivers:
  - name: 'webhook'
    webhook_configs:
      - url: 'http://your-service/alerts'
        send_resolved: true
```

## Alert Fatigue Prevention

1. Set appropriate thresholds
2. Use "for" duration to avoid flapping
3. Group related alerts
4. Use inhibition rules
5. Implement on-call rotations
6. Regular alert review and tuning
7. Auto-resolve when appropriate
8. Clear runbooks for each alert
