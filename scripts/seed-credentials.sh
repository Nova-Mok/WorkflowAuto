#!/bin/bash
# Seed Aspire credentials into Platform Auth Service

set -e

source .env

echo "🌱 Seeding Aspire credentials..."

# Wait for auth service to be ready
echo "⏳ Waiting for Platform Auth Service..."
until curl -s http://localhost:8001/health > /dev/null; do
    echo "   Waiting for auth service to start..."
    sleep 2
done

# Seed Aspire credentials
echo "💾 Creating Aspire credentials for workspace: $DEFAULT_WORKSPACE_ID"

curl -X POST http://localhost:8001/credentials \
  -H "Authorization: Bearer $INTERNAL_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"workspace_id\": \"$DEFAULT_WORKSPACE_ID\",
    \"connector_id\": \"aspire-field-management\",
    \"auth_type\": \"oauth2_client_credentials\",
    \"credential_data\": {
      \"client_id\": \"$ASPIRE_CLIENT_ID\",
      \"client_secret\": \"$ASPIRE_CLIENT_SECRET\",
      \"token_url\": \"$ASPIRE_BASE_URL/../oauth/token\",
      \"scopes\": [\"read\", \"write\"]
    }
  }" \
  -w "\nHTTP Status: %{http_code}\n"

echo "✅ Credentials seeded successfully"