#!/bin/bash

# Typesense Docker Swarm Cluster Setup Script
# This script helps you deploy a Typesense cluster across multiple Docker Swarm nodes

echo "🚀 Typesense Docker Swarm Cluster Setup"
echo "========================================"

# Check if Docker Swarm is initialized
if ! docker info --format '{{.Swarm.LocalNodeState}}' | grep -q active; then
    echo "❌ Docker Swarm is not initialized on this node."
    echo "Please run the following command on your manager node:"
    echo "docker swarm init --advertise-addr \$(hostname -i)"
    echo ""
    echo "Then add worker nodes using the join token provided."
    exit 1
fi

echo "✅ Docker Swarm is active"

# Check if we're on a manager node
SWARM_ROLE=$(docker info --format '{{.Swarm.ControlAvailable}}')
if [ "$SWARM_ROLE" != "true" ]; then
    echo "❌ This script must be run on a Docker Swarm manager node"
    exit 1
fi

echo "✅ Running on Docker Swarm manager node"

# Create overlay network if it doesn't exist
if ! docker network ls | grep -q ts_net; then
    echo "📡 Creating overlay network 'ts_net'..."
    docker network create \
        --driver overlay \
        --subnet=10.11.0.0/16 \
        ts_net
    echo "✅ Network created successfully"
else
    echo "✅ Network 'ts_net' already exists"
fi

# Label nodes for placement constraints
echo ""
echo "🏷️  Node labeling for placement constraints"
echo "You need to label your nodes to control where each Typesense instance runs."
echo "Available nodes:"
docker node ls

echo ""
echo "Please run these commands to label your nodes:"
echo "docker node update --label-add typesense-node=node1 <NODE_1_ID>"
echo "docker node update --label-add typesense-node=node2 <NODE_2_ID>"
echo "docker node update --label-add typesense-node=node3 <NODE_3_ID>"
echo ""
echo "Replace <NODE_X_ID> with the actual node IDs from the list above."
echo ""

read -p "Have you labeled your nodes? (y/n): " nodes_labeled

if [ "$nodes_labeled" != "y" ]; then
    echo "Please label your nodes first, then run this script again."
    exit 1
fi

# Create data directories on all nodes
echo "📁 Creating data directories on all nodes..."
echo "Run these commands on each worker node:"
echo "mkdir -p /var/lib/typesense-data-1/"
echo "mkdir -p /var/lib/typesense-data-2/"
echo "mkdir -p /var/lib/typesense-data-3/"
echo ""

read -p "Have you created the data directories on all nodes? (y/n): " dirs_created

if [ "$dirs_created" != "y" ]; then
    echo "Please create the data directories first, then run this script again."
    exit 1
fi

# Deploy the stack
echo "🚀 Deploying Typesense cluster..."
if [ -f "docker-stack.yml" ]; then
    docker stack deploy --compose-file docker-stack.yml typesense-cluster
    echo "✅ Stack deployed successfully!"
    
    echo ""
    echo "📊 Checking deployment status..."
    sleep 5
    docker stack ps typesense-cluster
    
    echo ""
    echo "🔍 To check cluster health, wait a few minutes then run:"
    echo "docker service logs typesense-cluster_typesense-1"
    echo "docker service logs typesense-cluster_typesense-2"
    echo "docker service logs typesense-cluster_typesense-3"
    
    echo ""
    echo "🌐 Access your cluster at:"
    echo "Node 1: http://your-node-ip:7108"
    echo "Node 2: http://your-node-ip:8108"
    echo "Node 3: http://your-node-ip:9108"
    
    echo ""
    echo "🔧 To test cluster status:"
    echo "curl 'http://your-node-ip:7108/debug' -H 'x-typesense-api-key: xyz'"
    
else
    echo "❌ docker-stack.yml not found!"
    exit 1
fi
