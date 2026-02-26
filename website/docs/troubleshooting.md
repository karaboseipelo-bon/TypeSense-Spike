---
sidebar_position: 8
---

# Troubleshooting

## Common Issues

1. **Services not starting**: Check data directory permissions
2. **Nodes can't communicate**: Verify overlay network and firewall rules
3. **Leader election fails**: Ensure all nodes can reach each other on peering ports
4. **Service placement issues**: Verify node labels are set correctly

## Useful Commands

```bash
# Check overlay network
docker network ls
docker network inspect ts_net

# Check service constraints
docker service inspect typesense-cluster_typesense-1

# View all swarm nodes
docker node ls

# Check node labels
docker node inspect <node-id>

# Monitor RocksDB performance
tail -f analytics1/db/LOG
tail -f analytics2/db/LOG
tail -f analytics3/db/LOG

# Check data directory permissions
ls -la analytics*/
ls -la data/
```

## Database Monitoring

Monitor RocksDB performance using the analytics logs:

```bash
# View compaction statistics
grep "Compaction Stats" analytics1/db/LOG

# Check cache usage
grep "Block cache" analytics*/db/LOG

# Monitor write performance
grep "writes per commit" analytics*/db/LOG
```

## Cluster Quorum Recovery

If your Typesense cluster loses quorum (majority of nodes unavailable), follow these recovery procedures:

### Symptoms of Quorum Loss

- API requests return connection errors or timeouts
- Cluster becomes read-only or unresponsive
- Only minority of nodes are accessible

### Recovery Methods

#### 1. Standard Recovery (Restart Failed Nodes)

If nodes are simply stopped or crashed:

```bash
# For Docker Compose
docker-compose down
docker-compose up -d

# Verify recovery
./comprehensive-test.sh
```

#### 2. Single-Node Bootstrap Recovery

When only one node is recoverable with latest data:

```bash
# Stop all nodes
docker-compose down

# Identify the node with most recent data (check logs/timestamps)
# Start only that node temporarily
docker run -d \
  --name typesense-recovery \
  -p 8108:8108 \
  -v typesense-data-1:/data \
  -v ./analytics1:/data/analytics \
  typesense/typesense:29.0 \
  --data-dir=/data \
  --api-key=xyz \
  --api-port=8108 \
  --enable-cors \
  --cluster-name=my-cluster-recovery \
  --enable-search-analytics \
  --analytics-dir=/data/analytics

# Verify data integrity
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8108/debug
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8108/collections

# Once verified, stop recovery node and restart full cluster
docker stop typesense-recovery && docker rm typesense-recovery
docker-compose up -d
```

#### 3. Complete Cluster Rebuild

:::danger This will delete all data
Use only as last resort.
:::

```bash
# Stop and remove everything
docker-compose down -v

# Remove all data (DESTRUCTIVE)
sudo rm -rf ./data/typesense-data-*
sudo rm -rf ./analytics*

# Recreate directory structure
mkdir -p ./analytics{1,2,3}/db
mkdir -p ./data/typesense-data-{1,2,3}

# Restart cluster
docker-compose up -d
```

### Post-Recovery Verification

Always verify cluster health after recovery:

```bash
# Run comprehensive tests
./comprehensive-test.sh

# Check cluster status on all nodes
for port in 8108 8208 8308; do
    echo "=== Node on port $port ==="
    curl -s -H "X-TYPESENSE-API-KEY: xyz" "http://localhost:$port/health" || echo "Node unreachable"
    echo ""
done

# Verify data consistency
./test-cluster.sh
```

## Common Issues & Solutions

### Node Won't Start

```bash
# Check logs for specific errors
docker-compose logs typesense-1

# Common fixes:
# 1. Port conflicts
sudo lsof -i :8108  # Check if port is in use

# 2. Permission issues
sudo chown -R $(whoami):$(whoami) ./data ./analytics*

# 3. Corrupted data directory
rm -rf ./data/typesense-data-X/*  # Replace X with problem node number
```

### Performance Issues

```bash
# Check resource usage
docker stats

# Monitor analytics logs for errors
tail -f analytics*/db/LOG

# Check for high memory usage
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8108/stats.json
```

### Data Corruption Recovery

```bash
# Export data before recovery
curl -H "X-TYPESENSE-API-KEY: xyz" \
  "http://localhost:8108/collections/your-collection/documents/export" > backup.jsonl

# Check RocksDB integrity
grep -i "corruption\|error" analytics*/db/LOG

# If corruption found, rebuild affected node:
docker-compose stop typesense-X  # Replace X with affected node
rm -rf ./data/typesense-data-X/* ./analyticsX/*
docker-compose up -d typesense-X
```

## Prevention & Monitoring

### Regular Health Checks

Add to crontab for automated monitoring:

```bash
# Check every 5 minutes
*/5 * * * * /path/to/your/test-cluster.sh >> /var/log/typesense-health.log 2>&1
```

### Backup Strategy

```bash
#!/bin/bash
# backup.sh - Run daily
DATE=$(date +%Y%m%d_%H%M%S)
tar -czf "typesense_backup_$DATE.tar.gz" \
  data/ analytics1/ analytics2/ analytics3/ nodes.json

# Keep only last 7 days
find . -name "typesense_backup_*.tar.gz" -mtime +7 -delete
```

### Log Monitoring

Monitor these log patterns for early warning signs:

```bash
# Check for critical errors
docker-compose logs | grep -i "error\|fail\|corruption\|timeout"

# Monitor cluster communication
docker-compose logs | grep -i "raft\|leader\|election"
```

## Getting Help

If these troubleshooting steps don't resolve your issue:

1. **Collect Debug Information**:

   ```bash
   # System info
   docker --version
   docker-compose --version

   # Cluster state
   ./comprehensive-test.sh > debug-output.txt 2>&1
   docker-compose logs > cluster-logs.txt 2>&1
   ```

2. **Check Resources**:

   - [Typesense Documentation](https://typesense.org/docs/)
   - [GitHub Issues](https://github.com/typesense/typesense/issues)
   - [Community Forum](https://github.com/typesense/typesense/discussions)

3. **Include in Bug Reports**:
   - Output from debug commands above
   - Your `docker-compose.yml` configuration
   - Specific error messages from logs
   - Steps to reproduce the issue
