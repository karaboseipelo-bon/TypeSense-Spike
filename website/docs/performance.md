---
sidebar_position: 7
---

# Performance Monitoring

## RocksDB Analytics

Each node provides detailed performance metrics via RocksDB logs:

- **Compaction stats**: Database optimization metrics
- **Cache performance**: Block cache hit rates and usage
- **Write performance**: Throughput and latency statistics
- **Storage efficiency**: Space amplification and compression ratios

## Key Metrics to Monitor

```bash
# Overall database health
grep "DB Stats" analytics*/db/LOG

# Compaction performance
grep "Compaction Stats" analytics*/db/LOG

# Cache efficiency
grep "Block cache" analytics*/db/LOG
```
