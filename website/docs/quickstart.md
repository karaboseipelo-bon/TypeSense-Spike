---
sidebar_position: 2
---

# Quick Start

## Local Development Cluster

Start a 3-node Typesense cluster locally:

```bash
# Start the cluster
docker-compose up -d

# Verify cluster health
./comprehensive-test.sh

# Check individual nodes
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8108/debug  # Node 1 (Leader)
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8208/debug  # Node 2 (Follower)
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8308/debug  # Node 3 (Follower)

# If you are intending on using the spike postman collection to inteface with the newly created Typesense instance
./import-books.sh
```

## Docker Swarm Deployment

For production multi-host clusters:

```bash
# Initialize Docker Swarm (on manager node)
docker swarm init

# Deploy the cluster
./deploy-local.sh

# Or use specific stack files
docker stack deploy -c docker-stack.yml typesense
```
