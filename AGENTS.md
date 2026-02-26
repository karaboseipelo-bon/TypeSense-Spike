# AGENTS.md

## Cursor Cloud specific instructions

### Services overview

This repo has two services:

1. **Typesense Cluster** (3-node search engine cluster via Docker Compose) - the core product
2. **Docusaurus docs site** (in `website/`) - optional documentation website

### Starting the Typesense cluster

Requires Docker. Start with `docker compose up -d` from the repo root. The cluster exposes 3 nodes:
- Node 1: `http://localhost:8108`
- Node 2: `http://localhost:8208`
- Node 3: `http://localhost:8308`

API key: `xyz`. Wait ~10 seconds after startup for leader election before running tests.

### Running tests

- **Basic test**: `bash test-cluster.sh` — tests connectivity, CRUD, and cross-node search
- **Comprehensive test**: `bash comprehensive-test.sh` — requires a `companies` collection with 6 documents pre-loaded. Has a known bug: `set -e` combined with `((leader_count++))` when starting at 0 causes premature exit. Workaround: run with `bash -c 'source <(sed "s/set -e//" comprehensive-test.sh)'`
- **Performance test**: `bash performance-test.sh` — requires `bc` and `jq`

To set up the `companies` collection for comprehensive tests:
```bash
curl -s -X POST "http://localhost:8108/collections" -H "X-TYPESENSE-API-KEY: xyz" -H "Content-Type: application/json" -d @test-collection.json
curl -s -X POST "http://localhost:8108/collections/companies/documents/import?action=create" -H "X-TYPESENSE-API-KEY: xyz" --data-binary @test-data.jsonl
# test-data.jsonl has only 5 documents; comprehensive-test.sh expects 6, so add a 6th manually
curl -s -X POST "http://localhost:8108/collections/companies/documents" -H "X-TYPESENSE-API-KEY: xyz" -H "Content-Type: application/json" -d '{"company_name": "Pied Piper", "num_employees": 50, "country": "USA"}'
```

### Docusaurus docs site

See `website/` directory. Standard commands in `website/package.json`:
- `npm start` — dev server on port 3000
- `npm run build` — production build

### Docker in Cloud Agent VMs

Docker must be configured for nested containers (fuse-overlayfs + iptables-legacy). The Docker daemon must be started manually with `sudo dockerd` and `/var/run/docker.sock` needs `chmod 666` for non-root access.
