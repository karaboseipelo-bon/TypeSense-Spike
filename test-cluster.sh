#!/bin/bash

# Test script for local Typesense cluster

echo "🧪 Testing Typesense Local Cluster"
echo "=================================="

# Function to test a node
test_node() {
    local port=$1
    local node_name=$2
    
    echo "Testing $node_name (localhost:$port)..."
    
    # Test health endpoint
    response=$(curl -s "http://localhost:$port/debug" -H "x-typesense-api-key: xyz" 2>/dev/null)
    
    if [ $? -eq 0 ] && [ ! -z "$response" ]; then
        echo "✅ $node_name is responding: $response"
        
        # Extract state from response
        state=$(echo $response | grep -o '"state":[0-9]*' | grep -o '[0-9]*')
        if [ "$state" = "1" ]; then
            echo "   🎯 $node_name is the LEADER"
        elif [ "$state" = "4" ]; then
            echo "   📡 $node_name is a FOLLOWER"
        else
            echo "   ⚠️  $node_name state: $state (unknown)"
        fi
    else
        echo "❌ $node_name is not responding"
        return 1
    fi
    echo ""
}

# Test all three nodes
echo "Testing cluster health..."
echo ""

test_node 8108 "Node 1"
test_node 8208 "Node 2"
test_node 8308 "Node 3"

# Test creating a collection and document
echo "🔍 Testing cluster functionality..."

# Create a test collection
echo "Creating test collection..."
create_response=$(curl -s -X POST "http://localhost:8108/collections" \
    -H "Content-Type: application/json" \
    -H "x-typesense-api-key: xyz" \
    -d '{
        "name": "test_collection",
        "fields": [
            {"name": "title", "type": "string"},
            {"name": "content", "type": "string"}
        ]
    }' 2>/dev/null)

# Check if collection was created successfully OR already exists
if echo "$create_response" | grep -q "test_collection"; then
    echo "✅ Collection created successfully or already exists"
elif echo "$create_response" | grep -q "already exists"; then
    echo "✅ Collection already exists, continuing with tests..."
else
    echo "❌ Failed to create collection: $create_response"
    echo ""
    echo "🎉 Cluster test completed!"
    echo ""
    echo "💡 Your cluster is running at:"
    echo "   - Node 1: http://localhost:8108"
    echo "   - Node 2: http://localhost:8208"
    echo "   - Node 3: http://localhost:8308"
    echo ""
    echo "📚 API Key: xyz"
    echo "🔧 To stop cluster: docker stack rm typesense-local"
    exit 1
fi

# Add a test document
echo "Adding test document..."
doc_response=$(curl -s -X POST "http://localhost:8108/collections/test_collection/documents" \
    -H "Content-Type: application/json" \
    -H "x-typesense-api-key: xyz" \
    -d '{
        "id": "1",
        "title": "Test Document",
        "content": "This is a test document for the cluster"
    }' 2>/dev/null)

if echo "$doc_response" | grep -q "Test Document"; then
    echo "✅ Document added successfully"
elif echo "$doc_response" | grep -q "already exists"; then
    echo "✅ Document already exists, continuing with tests..."
else
    echo "❌ Failed to add document: $doc_response"
    echo ""
    echo "🎉 Cluster test completed!"
    echo ""
    echo "💡 Your cluster is running at:"
    echo "   - Node 1: http://localhost:8108"
    echo "   - Node 2: http://localhost:8208"
    echo "   - Node 3: http://localhost:8308"
    echo ""
    echo "📚 API Key: xyz"
    echo "🔧 To stop cluster: docker stack rm typesense-local"
    exit 1
fi

# Test search from different nodes
echo "Testing search across cluster nodes..."

# Wait a moment for replication across cluster
echo "⏳ Waiting for replication..."
sleep 2

for port in 8108 8208 8308; do
    search_response=$(curl -s "http://localhost:$port/collections/test_collection/documents/search?q=test&query_by=title,content" \
        -H "x-typesense-api-key: xyz" 2>/dev/null)

    # Debug: show the actual response
    echo " Response: $search_response"
    
    if echo "$search_response" | grep -q "Test Document"; then
        echo "✅ Search working on port $port"
    elif echo "$search_response" | grep -q '"found":0'; then
        echo "⚠️  Search returned no results on port $port (collection may be empty)"
    elif echo "$search_response" | grep -q "error"; then
        echo "❌ Search error on port $port: $search_response"
    else
        echo "❌ Search failed on port $port - unexpected response"
    fi
    echo ""
done

# Clean up test collection
echo "Cleaning up test collection..."
curl -s -X DELETE "http://localhost:8108/collections/test_collection" \
    -H "x-typesense-api-key: xyz" > /dev/null 2>&1
echo "✅ Test collection removed"

echo ""
echo "🎉 Cluster test completed!"
echo ""
echo "💡 Your cluster is running at:"
echo "   - Node 1: http://localhost:8108"
echo "   - Node 2: http://localhost:8208"
echo "   - Node 3: http://localhost:8308"
echo ""
echo "📚 API Key: xyz"
echo "🔧 To stop cluster: docker stack rm typesense-local"
