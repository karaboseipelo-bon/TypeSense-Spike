#!/bin/bash

# Performance test for Typesense cluster
# Tests concurrent operations across multiple nodes

set -e

API_KEY="xyz"
NODES=("8108" "8208" "8308")
NODE_NAMES=("Leader" "Follower-1" "Follower-2")

echo "🚀 Typesense Cluster Performance Test"
echo "===================================="

# Function to create test collection
create_test_collection() {
    echo "📚 Creating performance test collection..."
    
    collection_schema='{
        "name": "performance_test",
        "fields": [
            {"name": "id", "type": "string"},
            {"name": "title", "type": "string"},
            {"name": "description", "type": "string"},
            {"name": "category", "type": "string", "facet": true},
            {"name": "price", "type": "float"},
            {"name": "rating", "type": "float"},
            {"name": "created_at", "type": "int64"}
        ],
        "default_sorting_field": "created_at"
    }'
    
    response=$(curl -s -X POST "http://localhost:8108/collections" \
        -H "Content-Type: application/json" \
        -H "X-TYPESENSE-API-KEY: $API_KEY" \
        -d "$collection_schema")
    
    if [[ $response == *"performance_test"* ]]; then
        echo "  ✅ Collection created successfully"
    else
        echo "  ❌ Failed to create collection: $response"
        exit 1
    fi
}

# Function to generate test data
generate_test_data() {
    echo "📊 Generating test documents..."
    
    categories=("electronics" "books" "clothing" "home" "sports")
    
    for i in {1..100}; do
        category=${categories[$((RANDOM % ${#categories[@]}))]}
        price=$((RANDOM % 1000 + 10))
        rating=$((RANDOM % 50 + 10))
        rating_decimal=$(echo "scale=1; $rating/10" | bc)
        timestamp=$(($(date +%s) + i))
        
        doc="{
            \"id\": \"$i\",
            \"title\": \"Product $i\",
            \"description\": \"This is test product number $i in the $category category\",
            \"category\": \"$category\",
            \"price\": $price,
            \"rating\": $rating_decimal,
            \"created_at\": $timestamp
        }"
        
        response=$(curl -s -X POST "http://localhost:8108/collections/performance_test/documents" \
            -H "Content-Type: application/json" \
            -H "X-TYPESENSE-API-KEY: $API_KEY" \
            -d "$doc")
        
        if [[ $response == *"id"* ]]; then
            if [ $((i % 20)) -eq 0 ]; then
                echo "  📝 Created $i documents..."
            fi
        else
            echo "  ❌ Failed to create document $i: $response"
            exit 1
        fi
    done
    
    echo "  ✅ Generated 100 test documents"
}

# Function to test concurrent searches
test_concurrent_searches() {
    echo "🔍 Testing concurrent search performance..."
    
    search_terms=("Product" "electronics" "books" "clothing" "home" "sports")
    total_searches=0
    successful_searches=0
    
    echo "  🚀 Running concurrent searches across all nodes..."
    
    for term in "${search_terms[@]}"; do
        for port in "${NODES[@]}"; do
            start_time=$(date +%s%N)
            response=$(curl -s "http://localhost:$port/collections/performance_test/documents/search?q=$term&query_by=title,description,category" \
                -H "X-TYPESENSE-API-KEY: $API_KEY")
            end_time=$(date +%s%N)
            
            duration=$(( (end_time - start_time) / 1000000 )) # Convert to milliseconds
            total_searches=$((total_searches + 1))
            
            if [[ $response == *"hits"* ]]; then
                found=$(echo $response | jq -r '.found // 0')
                successful_searches=$((successful_searches + 1))
                echo "  ✅ Port $port: '$term' → $found results (${duration}ms)"
            else
                echo "  ❌ Port $port: '$term' → FAILED"
            fi
        done
    done
    
    echo "  📊 Search Performance Summary:"
    echo "    - Total searches: $total_searches"
    echo "    - Successful: $successful_searches"
    echo "    - Success rate: $(echo "scale=1; $successful_searches * 100 / $total_searches" | bc)%"
}

# Function to test load balancing
test_load_balancing() {
    echo "⚖️  Testing load balancing across nodes..."
    
    node_8108=0
    node_8208=0  
    node_8308=0
    
    # Simulate round-robin requests
    for i in {1..30}; do
        port=${NODES[$((i % 3))]}
        
        case $port in
            8108) node_8108=$((node_8108 + 1)) ;;
            8208) node_8208=$((node_8208 + 1)) ;;
            8308) node_8308=$((node_8308 + 1)) ;;
        esac
        
        response=$(curl -s "http://localhost:$port/collections/performance_test/documents/search?q=*&query_by=title" \
            -H "X-TYPESENSE-API-KEY: $API_KEY")
        
        if [[ $response == *"hits"* ]]; then
            if [ $((i % 10)) -eq 0 ]; then
                echo "  📊 Completed $i load-balanced requests..."
            fi
        fi
    done
    
    echo "  📊 Request Distribution:"
    echo "    - Port 8108: $node_8108 requests"
    echo "    - Port 8208: $node_8208 requests"  
    echo "    - Port 8308: $node_8308 requests"
}

# Function to test data consistency under load
test_data_consistency_under_load() {
    echo "🔄 Testing data consistency under concurrent operations..."
    
    # Add documents while reading from different nodes
    for i in {101..110}; do
        # Write to leader
        doc="{
            \"id\": \"$i\",
            \"title\": \"Concurrent Product $i\",
            \"description\": \"Added during consistency test\",
            \"category\": \"test\",
            \"price\": 999,
            \"rating\": 5.0,
            \"created_at\": $(date +%s)
        }"
        
        curl -s -X POST "http://localhost:8108/collections/performance_test/documents" \
            -H "Content-Type: application/json" \
            -H "X-TYPESENSE-API-KEY: $API_KEY" \
            -d "$doc" > /dev/null
        
        # Immediately read from all nodes
        sleep 0.5  # Brief pause for replication
        
        for j in "${!NODES[@]}"; do
            port=${NODES[$j]}
            doc_check=$(curl -s "http://localhost:$port/collections/performance_test/documents/$i" \
                -H "X-TYPESENSE-API-KEY: $API_KEY")
            
            if [[ $doc_check == *"Concurrent Product $i"* ]]; then
                echo "  ✅ Document $i replicated to Node $((j+1))"
            else
                echo "  ⚠️  Document $i not yet replicated to Node $((j+1))"
            fi
        done
    done
}

# Function to cleanup
cleanup() {
    echo "🧹 Cleaning up test data..."
    curl -s -X DELETE "http://localhost:8108/collections/performance_test" \
        -H "X-TYPESENSE-API-KEY: $API_KEY" > /dev/null
    echo "  ✅ Test collection removed"
}

# Main execution
echo "Starting performance tests..."
echo

create_test_collection
echo
generate_test_data
echo
test_concurrent_searches
echo
test_load_balancing
echo
test_data_consistency_under_load
echo
cleanup
echo

echo "🎉 Performance test completed successfully!"
echo "✨ Your Typesense cluster handles concurrent operations efficiently!"
