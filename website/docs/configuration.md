---
sidebar_position: 4
---

# Configuration

## Node Configuration

The cluster uses the following setup:

| Node | API Port | Peering Port | Role |
|------|----------|--------------|------|
| typesense1 | 8108 | 8107 | Leader |
| typesense2 | 8208 | 8207 | Follower |
| typesense3 | 8308 | 8307 | Follower |

## Key Parameters

- **Version**: `typesense/typesense:29.0`
- **API Key**: `xyz` (change for production!)
- **Cluster Name**: `my-cluster`
- **Data Directory**: `/data` (persisted in Docker volumes)

## Critical Configuration Notes

1. **nodes.json Format**: Must be plain text, comma-separated values:

   ```
   typesense1:8107:8108,typesense2:8107:8108,typesense3:8107:8108
   ```

2. **Command Format**: Use array format in Docker Compose:

   ```yaml
   command: ["--data-dir=/data", "--api-key=xyz", "--nodes=/nodes.json", ...]
   ```

3. **Network Resolution**: Containers communicate using Docker network hostnames
