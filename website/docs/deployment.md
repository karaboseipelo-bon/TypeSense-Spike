---
sidebar_position: 5
---

# Deployment Guide

This guide explains how to deploy the Typesense cluster for both local development and production environments.

---

## Local Development (Docker Compose)

1. **Clone the repository**

   ```bash
   git clone <your-repo-url>
   cd typesense-nodes
   ```

2. **Start the cluster**

   ```bash
   ./deploy-local.sh
   # or manually:
   docker-compose up -d
   ```

3. **Verify cluster health**

   ```bash
   ./test-cluster.sh
   ```

---

## Production Deployment (Docker Swarm)

### Prerequisites

- 3+ physical/virtual machines with Docker 20.10+ installed
- Network connectivity between all nodes
- Open ports: 2377 (swarm), 7946, 4789, and Typesense ports (7107-7108, 8107-8108, 9107-9108)

### 1. Initialize Docker Swarm

On the **manager node**:

```bash
docker swarm init --advertise-addr $(hostname -i)
```

Save the join command output for worker nodes.

### 2. Join Worker Nodes

On each **worker node**:

```bash
docker swarm join --token <token> <manager-ip>:2377
```

### 3. Label Nodes

On the **manager node**:

```bash
docker node ls
docker node update --label-add typesense-node=node1 <MANAGER_NODE_ID>
docker node update --label-add typesense-node=node2 <WORKER_NODE_1_ID>
docker node update --label-add typesense-node=node3 <WORKER_NODE_2_ID>
```

### 4. Create Data Directories

On **all nodes**:

```bash
sudo mkdir -p /var/lib/typesense-data-1/
sudo mkdir -p /var/lib/typesense-data-2/
sudo mkdir -p /var/lib/typesense-data-3/
```

### 5. Deploy the Cluster

On the **manager node**:

```bash
./deploy-cluster.sh
# or manually:
docker stack deploy --compose-file docker-stack.yml typesense-cluster
```

### 6. Verify Deployment

```bash
docker stack ps typesense-cluster
docker service logs typesense-cluster_typesense-1
docker service logs typesense-cluster_typesense-2
docker service logs typesense-cluster_typesense-3
curl 'http://your-node-ip:7108/debug' -H 'x-typesense-api-key: xyz'
```

---

## Access Points

- Typesense API: `http://<node-ip>:8108`
- Cluster health: `http://<node-ip>:8108/health`

---

## Scaling and Updating

- To scale nodes or update configuration, edit the relevant YAML files and redeploy the stack.

---

For troubleshooting, see the [Troubleshooting Guide](/docs/troubleshooting).
