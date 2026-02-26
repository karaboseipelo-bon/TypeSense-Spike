## 🏗️ Docker Swarm Architecture

- **3 Typesense nodes** for high availability
- **Docker Swarm** for orchestration across multiple hosts
- **Overlay networking** for secure inter-node communication
- **Placement constraints** to ensure nodes run on different hosts

## 📋 Prerequisites

- **3+ physical/virtual machines** running Docker (for production)
- **Docker version 20.10+** on all nodes
- **Network connectivity** between all nodes
- **Open ports**: 2377 (swarm management), 7946 (container network discovery), 4789 (overlay network traffic)
- **Typesense ports**: 7107-7108, 8107-8108, 9107-9108

### Step 1: Initialize Docker Swarm

On your **manager node** (choose one machine):

```bash
# Initialize Docker Swarm
docker swarm init --advertise-addr $(hostname -i)
```

This will output a join command. **Save this command** - you'll need it for worker nodes.

### Step 2: Join Worker Nodes

On your **worker nodes** (the other machines), run the join command from Step 1:

```bash
# Example (use the actual command from your manager node)
docker swarm join --token SWMTKN-1-xxxxx... 192.168.1.100:2377
```

### Step 3: Verify Swarm Setup

On the **manager node**:

```bash
# Check all nodes are connected
docker node ls
```

You should see all your nodes listed with their roles.

### Step 4: Label Nodes

On the **manager node**, label your nodes to control service placement:

```bash
# Get node IDs
docker node ls

# Label nodes (replace NODE_IDs with actual IDs)
docker node update --label-add typesense-node=node1 <MANAGER_NODE_ID>
docker node update --label-add typesense-node=node2 <WORKER_NODE_1_ID>
docker node update --label-add typesense-node=node3 <WORKER_NODE_2_ID>
```

### Step 5: Create Data Directories

**On ALL nodes** (manager + workers), create the data directories:

```bash
sudo mkdir -p /var/lib/typesense-data-1/
sudo mkdir -p /var/lib/typesense-data-2/
sudo mkdir -p /var/lib/typesense-data-3/
```

### Step 6: Deploy the Cluster

On the **manager node**, in this directory:

```bash
# Clone or copy the files to your manager node
# Then run the deployment script
./deploy-cluster.sh

# Or deploy manually:
docker stack deploy --compose-file docker-stack.yml typesense-cluster
```

### Step 7: Verify Deployment

```bash
# Check service status
docker stack ps typesense-cluster

# Check logs
docker service logs typesense-cluster_typesense-1
docker service logs typesense-cluster_typesense-2
docker service logs typesense-cluster_typesense-3

# Test cluster health (replace with your node IP)
curl 'http://your-node-ip:7108/debug' -H 'x-typesense-api-key: xyz'
curl 'http://your-node-ip:8108/debug' -H 'x-typesense-api-key: xyz'
curl 'http://your-node-ip:9108/debug' -H 'x-typesense-api-key: xyz'
```

## 🔧 Configuration Files

- **`docker-stack.yml`**: Main Docker Swarm stack configuration
- **`nodes`**: Cluster node configuration (hostname:peering_port:api_port)
- **`deploy-cluster.sh`**: Automated deployment script

## 🌐 Access Points

Once deployed, your cluster will be available at:

- **Node 1**: `http://any-node-ip:7108`
- **Node 2**: `http://any-node-ip:8108` 
- **Node 3**: `http://any-node-ip:9108`

## � Cluster Management

### Check Cluster Status

```bash
# Service status
docker stack services typesense-cluster

# Detailed service info
docker service ps typesense-cluster_typesense-1

# Live logs
docker service logs -f typesense-cluster_typesense-1
```

### Health Check

A healthy cluster should show one node with `"state":1` (leader) and others with `"state":4` (followers):

```bash
curl 'http://node-ip:7108/debug' -H 'x-typesense-api-key: xyz'
# Expected: {"state":1,"version":"x.x.x"} or {"state":4,"version":"x.x.x"}
```

### Verify Cluster Status

Your cluster should show this healthy state:

```bash
# Node 1 (Leader) - State 1
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8108/debug
# Expected: {"state":1,"version":"29.0"}

# Node 2 (Follower) - State 4  
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8208/debug
# Expected: {"state":4,"version":"29.0"}

# Node 3 (Follower) - State 4
curl -H "X-TYPESENSE-API-KEY: xyz" http://localhost:8308/debug  
# Expected: {"state":4,"version":"29.0"}
```

### Scale or Update

```bash
# Update the stack
docker stack deploy --compose-file docker-stack.yml typesense-cluster

# Remove the stack
docker stack rm typesense-cluster
```


## 🔒 Security Considerations

- **Change the API key** from `xyz` to a secure value in `docker-stack.yml`
- **Configure firewall rules** to restrict access to Typesense ports
- **Use TLS/SSL** in production (configure reverse proxy)
- **Enable authentication** if exposing to public networks

## 🏗️ Architecture

For detailed system architecture and component diagrams, see [architecture-diagram.md](architecture-diagram.md).

### High-Level Overview
- **3 Typesense nodes** for high availability
- **Docker Swarm** for orchestration across multiple hosts
- **Overlay networking** for secure inter-node communication
- **RocksDB storage** with analytics and performance monitoring
- **Placement constraints** to ensure nodes run on different hosts