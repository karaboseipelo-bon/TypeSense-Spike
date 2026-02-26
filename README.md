# Typesense Cluster Setup

A complete Typesense cluster implementation featuring both local Docker Compose setup and production-ready Docker Swarm configurations.

## 🎯 Overview

This repository provides multiple deployment options for Typesense clusters:

- **Local Development**: 3-node cluster using Docker Compose  
- **Docker Swarm**: Production-ready multi-host cluster
- **Testing Suite**: Comprehensive cluster validation tools

## 📚 Documentation

Documentation is available in two formats:

- **Markdown files**: See the [docs/](docs/) folder for raw markdown
- **Docusaurus site**: Run `cd website && npm start` for an interactive docs site at http://localhost:3000

- [Quick Start](docs/quickstart.md)
- [Deployment Guide](docs/deployment.md)
- [Configuration](docs/configuration.md)
- [Testing & Validation](docs/testing.md)
- [Troubleshooting & Recovery](docs/troubleshooting.md)
- [Performance Monitoring](docs/performance.md)
- [Security Best Practices](docs/security.md)
- [Architecture Overview](docs/architecture.md)
- [Resources](docs/resources.md)
- [Project Success Summary](SUMMARY.md)

## 📁 File Structure

```
├── docker-compose.yml
├── nodes.json
├── docker-stack.yml
├── docker-stack-local.yml
├── deploy-cluster.sh
├── deploy-local.sh
├── test-cluster.sh
├── comprehensive-test.sh
├── performance-test.sh
├── test-collection.json
├── test-data.jsonl
├── SUMMARY.md
├── architecture-diagram.md
├── analytics1/
├── analytics2/
├── analytics3/
├── data/
└── README.md
```

See the [docs/](docs/) directory for detailed guides.

## TODO

- The comprehensive-test need to be updated to name the 