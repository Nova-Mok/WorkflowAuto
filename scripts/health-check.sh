#!/bin/bash
# Comprehensive health check for all services

set -e

echo "🏥 Running Aspire Platform health check..."

# Service endpoints to check
SERVICES=(
    "Platform Auth Service:http://localhost:8001/health"
    "Aspire MCP Server:http://localhost:8002/health" 
    "Proposal Agent:http://localhost:8003/health"
)

# Database connections to check
DATABASES=(
    "PostgreSQL:postgresql://aspire_user:aspire_pass@localhost:5432/aspire_platform"
    "Redis:redis://localhost:6379"
)

# Check services
for service in "${SERVICES[@]}"; do
    IFS=':' read -r name url <<< "$service"
    echo -n "🔍 Checking $name... "
    
    if curl -s "$url" > /dev/null; then
        echo "✅ Healthy"
    else
        echo "❌ Unhealthy"
        exit 1
    fi
done

# Check PostgreSQL
echo -n "🔍 Checking PostgreSQL... "
if pg_isready -h localhost -p 5432 -U aspire_user > /dev/null 2>&1; then
    echo "✅ Connected"
else
    echo "❌ Connection failed"
    exit 1
fi

# Check Redis
echo -n "🔍 Checking Redis... "
if redis-cli -h localhost -p 6379 ping > /dev/null 2>&1; then
    echo "✅ Connected" 
else
    echo "❌ Connection failed"
    exit 1
fi

# Test end-to-end token flow
echo -n "🔍 Testing token resolution... "
source .env
TOKEN_RESPONSE=$(curl -s -w "%{http_code}" \
  "http://localhost:8001/token?workspace_id=$DEFAULT_WORKSPACE_ID&connector_id=aspire-field-management" \
  -H "Authorization: Bearer $INTERNAL_API_KEY")

HTTP_CODE="${TOKEN_RESPONSE: -3}"
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ Token flow working"
else
    echo "❌ Token flow failed (HTTP $HTTP_CODE)"
    exit 1
fi

echo "🎉 All services healthy!"
echo "🚀 Platform ready for development"