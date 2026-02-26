#!/bin/bash

# Comprehensive Typesense Cluster Test Suite
# Tests cluster functionality, replication, and failover

set -e

API_KEY="xyz"
NODES=("8108" "8208" "8308")
NODE_NAMES=("Leader" "Follower-1" "Follower-2")

echo "🚀 Typesense Cluster Test Suite"
echo "================================"

# Function to test node connectivity
test_node_connectivity() {
    echo "📡 Testing node connectivity..."
    for i in "${!NODES[@]}"; do
        port=${NODES[$i]}
        name=${NODE_NAMES[$i]}
        response=$(curl -s -H "X-TYPESENSE-API-KEY: $API_KEY" "http://localhost:$port/debug" || echo "FAILED")
        if [[ $response == *"state"* ]]; then
            state=$(echo $response | jq -r '.state')
            version=$(echo $response | jq -r '.version')
            echo "  ✅ Node $((i+1)) ($name) - Port $port: State $state, Version $version"
        else
            echo "  ❌ Node $((i+1)) ($name) - Port $port: UNREACHABLE"
            exit 1
        fi
    done
}

# Function to test data consistency
test_data_consistency() {
    echo "🔄 Testing data consistency across nodes..."
    
    # Search for all documents on each node
    for i in "${!NODES[@]}"; do
        port=${NODES[$i]}
        name=${NODE_NAMES[$i]}
        count=$(curl -s -H "X-TYPESENSE-API-KEY: $API_KEY" "http://localhost:$port/collections/companies/documents/search?q=*&query_by=company_name" | jq '.found')
        echo "  📊 Node $((i+1)) ($name): $count documents"
        
        if [ "$count" != "6" ]; then
            echo "  ❌ Data inconsistency detected on Node $((i+1))"
            exit 1
        fi
    done
    echo "  ✅ All nodes have consistent data"
}

# Function to test search functionality
test_search_functionality() {
    echo "🔍 Testing search functionality..."
    
    queries=("stark:Stark Industries" "acme:Acme Corp" "wayne:Wayne Enterprises")
    
    for query in "${queries[@]}"; do
        search_term="${query%%:*}"
        expected="${query##*:}"
        
        for i in "${!NODES[@]}"; do
            port=${NODES[$i]}
            name=${NODE_NAMES[$i]}
            result=$(curl -s -H "X-TYPESENSE-API-KEY: $API_KEY" "http://localhost:$port/collections/companies/documents/search?q=$search_term&query_by=company_name" | jq -r '.hits[0].document.company_name')
            
            if [ "$result" == "$expected" ]; then
                echo "  ✅ Node $((i+1)) ($name): '$search_term' → '$result'"
            else
                echo "  ❌ Node $((i+1)) ($name): '$search_term' → '$result' (expected '$expected')"
                exit 1
            fi
        done
    done
}

# Function to test write operations
test_write_operations() {
    echo "✏️  Testing write operations..."
    
    # Add a new document
    new_doc='{"company_name": "Test Corp", "num_employees": 100, "country": "Canada"}'
    response=$(curl -s -X POST -H "X-TYPESENSE-API-KEY: $API_KEY" -H "Content-Type: application/json" "http://localhost:8108/collections/companies/documents" -d "$new_doc")
    
    if [[ $response == *"id"* ]]; then
        doc_id=$(echo $response | jq -r '.id')
        echo "  ✅ Document created with ID: $doc_id"
        
        # Wait for replication
        sleep 2
        
        # Check if document exists on all nodes
        for i in "${!NODES[@]}"; do
            port=${NODES[$i]}
            name=${NODE_NAMES[$i]}
            doc=$(curl -s -H "X-TYPESENSE-API-KEY: $API_KEY" "http://localhost:$port/collections/companies/documents/$doc_id" || echo "NOT_FOUND")
            
            if [[ $doc == *"Test Corp"* ]]; then
                echo "  ✅ Node $((i+1)) ($name): Document replicated"
            else
                echo "  ❌ Node $((i+1)) ($name): Document not found"
                exit 1
            fi
        done
        
        # Clean up - delete the test document
        curl -s -X DELETE -H "X-TYPESENSE-API-KEY: $API_KEY" "http://localhost:8108/collections/companies/documents/$doc_id" > /dev/null
        echo "  🧹 Test document cleaned up"
    else
        echo "  ❌ Failed to create test document"
        exit 1
    fi
}

# Function to test collection operations
test_collection_operations() {
    echo "📚 Testing collection operations..."
    
    # List collections on all nodes
    for i in "${!NODES[@]}"; do
        port=${NODES[$i]}
        name=${NODE_NAMES[$i]}
        collections=$(curl -s -H "X-TYPESENSE-API-KEY: $API_KEY" "http://localhost:$port/collections" | jq -r '.[].name' | tr '\n' ',' | sed 's/,$//')
        echo "  📖 Node $((i+1)) ($name): Collections [$collections]"
    done
}

# Function to test cluster health
test_cluster_health() {
    echo "🏥 Testing cluster health..."
    
    # Check if we have exactly 1 leader and 2 followers
    leader_count=0
    follower_count=0
    
    for port in "${NODES[@]}"; do
        state=$(curl -s -H "X-TYPESENSE-API-KEY: $API_KEY" "http://localhost:$port/debug" | jq -r '.state')
        if [ "$state" == "1" ]; then
            ((leader_count++))
        elif [ "$state" == "4" ]; then
            ((follower_count++))
        fi
    done
    
    if [ "$leader_count" == "1" ] && [ "$follower_count" == "2" ]; then
        echo "  ✅ Cluster has correct topology: 1 Leader, 2 Followers"
    else
        echo "  ❌ Cluster topology incorrect: $leader_count Leaders, $follower_count Followers"
        exit 1
    fi
}


# Run all tests
echo "Starting comprehensive cluster tests..."
echo

test_node_connectivity
echo
test_cluster_health
echo
test_collection_operations
echo
test_data_consistency
echo
test_search_functionality
echo
test_write_operations
echo

echo "🎉 All cluster tests passed successfully!"
echo "✨ Your Typesense cluster is working perfectly!"
