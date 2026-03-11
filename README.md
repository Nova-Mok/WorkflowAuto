# Aspire Platform

A sophisticated workflow automation and ontology-driven app builder system combining field service automation with intelligent application generation capabilities.

## Quick Start (5 minutes)

```bash
# 1. Clone and setup environment
git clone <aspire-platform-repo>
cd aspire-platform
./scripts/setup.sh

# 2. Start all services  
docker-compose up -d

# 3. Seed credentials
./scripts/seed-credentials.sh

# 4. Verify everything is working
./scripts/health-check.sh

# 5. Test proposal generation
curl -X POST http://localhost:8003/run \
  -H "Content-Type: application/json" \
  -d '{
    "workspace_id": "ws_local",
    "opportunity_id": 12345,
    "proposal_tone": "professional",
    "generate_after_image": true
  }'
```

## Architecture Overview

The Aspire Platform integrates two major systems:

1. **Workflow Automation Platform** - Field service business automation
2. **Ontology-Driven App Builder** - AI-powered application generation

```
┌─────────────────────────────────────────────────────────────┐
│                    Marketplace UI + App Builder             │
├─────────────────────────────────────────────────────────────┤
│                   App Runtime Layer                         │
├─────────────────────────────────────────────────────────────┤
│               Platform Agent Library                        │
│      FetchAgent  ImageAgent  TextAgent  WriteAgent          │
├─────────────────────────────────────────────────────────────┤
│              MCP Connector Layer                            │
│   Aspire MCP Server  ·  Future connector MCP servers        │
├─────────────────────────────────────────────────────────────┤
│              Platform Auth Service                          │
│     Credential store · Token cache · Auth strategies        │
├─────────────────────────────────────────────────────────────┤
│                 Ontology & Semantic Layer                   │
│   Business concepts · Metrics · Relationships · Signals     │
└─────────────────────────────────────────────────────────────┘
```

## Services

### Platform Auth Service (Port 8001)
- Secure credential storage with encryption
- OAuth2 client credentials flow
- Token caching with Redis
- Multi-tenant workspace isolation

### Aspire MCP Server (Port 8002)  
- MCP (Model Context Protocol) tools for Aspire API
- Guard field validation per connector schema
- Rate limiting and retry logic
- Agent-inferred field processing

### Proposal Agent (Port 8003)
- PydanticAI-based intelligent agent
- Multi-step proposal generation workflow
- Claude Sonnet 4-5 integration
- Observability with Pydantic Logfire

## Development Workflow

### Starting Development Session
```bash
# Check service status
docker-compose ps

# Start services if not running
docker-compose up -d

# Watch logs (optional)
docker-compose logs -f proposal-agent
```

### Making Changes
```bash
# Rebuild specific service after code changes
docker-compose build proposal-agent
docker-compose up -d proposal-agent

# Or rebuild all services
docker-compose build
docker-compose up -d
```

### Testing
```bash
# Run unit tests for each service
cd platform-auth-service && pytest
cd aspire-mcp-server && pytest  
cd proposal-agent && pytest

# Run integration tests
pytest tests/integration/

# Run end-to-end tests
pytest tests/e2e/ --slow
```

## Implementation Phases

### Phase 1: Foundation Infrastructure ✅ Ready
- **1.1**: Platform Auth Service - Credential storage and token management
- **1.2**: Aspire MCP Server - MCP tools for Aspire API integration

### Phase 2: Core Workflow Agent
- **2.1**: Proposal Generation Agent - PydanticAI agent implementation  
- **2.2**: React UI Prototype - 4-screen user interface
- **2.4**: UI Learning Documentation - UX patterns for Phase 4 runtime

### Phase 3-7: Advanced Features
- Agent primitive extraction
- Ontology foundation
- Runtime engine
- App builder
- Marketplace platform

## Environment Configuration

Copy `.env.example` to `.env` and configure:

- `ENCRYPTION_KEY` - Generate with provided Python command
- `ASPIRE_CLIENT_ID` / `ASPIRE_CLIENT_SECRET` - From Aspire admin
- `ANTHROPIC_API_KEY` - From Anthropic Console
- `ASPIRE_BASE_URL` - Your Aspire API endpoint

## Technology Stack

| Component | Technology | Rationale |
|-----------|------------|-----------|
| **Agent Framework** | PydanticAI | Type safety, Anthropic native |
| **LLM** | Claude Sonnet 4-5 | Best reasoning capabilities |
| **Frontend** | Next.js + React | Server-side rendering, performance |
| **Backend** | FastAPI | Async, type hints, performance |
| **Database** | PostgreSQL | Reliability, JSONB support |
| **Cache** | Redis | Performance, pub/sub |
| **Container** | Docker | Consistent deployment |

## Documentation

- `docs/` - Complete architectural specifications
- `Implementation_Roadmap.md` - Detailed implementation plan
- Individual service README files (coming in respective phases)

## Support

- **Setup Issues**: Run `./scripts/health-check.sh` for diagnostics
- **Service Issues**: Check `docker-compose logs <service-name>`
- **API Issues**: Verify `.env` configuration and Aspire connectivity

---

**Status**: Phase 1 ready for development  
**Next**: Implement Platform Auth Service following `docs/platform-auth-service-spec.md`