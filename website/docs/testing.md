---
sidebar_position: 6
---

# Testing

## Basic Health Check

```bash
# Test cluster connectivity
./test-cluster.sh
```

## Comprehensive Testing

```bash
# Run full test suite
chmod +x comprehensive-test.sh
./comprehensive-test.sh
```

## Collection Testing

```bash
./performance-test.sh
```

The comprehensive test suite validates:

- Node connectivity and health
- Cluster topology (1 Leader, 2 Followers)
- Collection operations
- Data consistency across nodes
- Search functionality
- Write operations and replication

## Example Test Data

```bash
# Create test collection
curl -X POST http://localhost:8108/collections \
  -H "Content-Type: application/json" \
  -H "X-TYPESENSE-API-KEY: xyz" \
  -d '{
    "name": "companies",
    "fields": [
      {"name": "company_name", "type": "string"},
      {"name": "num_employees", "type": "int32"},
      {"name": "country", "type": "string", "facet": true}
    ],
    "default_sorting_field": "num_employees"
  }'

# Search across cluster
curl -H "X-TYPESENSE-API-KEY: xyz" \
  "http://localhost:8108/collections/companies/documents/search?q=stark&query_by=company_name"
```
