#!/bin/bash
# Aspire Platform Environment Setup Script

set -e

echo "🚀 Setting up Aspire Platform development environment..."

# Check required commands
command -v docker >/dev/null 2>&1 || { echo "❌ Docker is required but not installed. Aborting." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "❌ Python 3 is required but not installed. Aborting." >&2; exit 1; }

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo "📝 Creating .env file from template..."
    cp .env.example .env
    
    # Generate encryption key
    echo "🔐 Generating encryption key..."
    ENCRYPTION_KEY=$(python3 -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())")
    
    # Update .env file
    sed -i.bak "s/your-32-byte-base64-encryption-key-here/$ENCRYPTION_KEY/" .env
    rm .env.bak
    
    echo "✅ Generated encryption key and saved to .env"
    echo "⚠️  Please update the following in .env:"
    echo "   - ASPIRE_CLIENT_ID"
    echo "   - ASPIRE_CLIENT_SECRET"  
    echo "   - ANTHROPIC_API_KEY"
    echo "   - ASPIRE_BASE_URL"
else
    echo "✅ .env file already exists"
fi

# Validate required environment variables
echo "🔍 Validating environment configuration..."

source .env

MISSING_VARS=()

[ -z "$ENCRYPTION_KEY" ] && MISSING_VARS+=("ENCRYPTION_KEY")
[ -z "$ANTHROPIC_API_KEY" ] && MISSING_VARS+=("ANTHROPIC_API_KEY")
[ -z "$ASPIRE_BASE_URL" ] && MISSING_VARS+=("ASPIRE_BASE_URL")

if [ ${#MISSING_VARS[@]} -ne 0 ]; then
    echo "❌ Missing required environment variables:"
    printf '   - %s\n' "${MISSING_VARS[@]}"
    echo "Please update .env file before proceeding."
    exit 1
fi

echo "✅ Environment validation passed"

# Create required directories
echo "📁 Creating required directories..."
mkdir -p data
mkdir -p logs

# Set up Docker volumes
echo "🐳 Initializing Docker volumes..."
docker volume create aspire_platform_auth-data || true
docker volume create aspire_platform_postgres_data || true
docker volume create aspire_platform_redis_data || true

echo "🎉 Setup complete! Next steps:"
echo "   1. Run: docker-compose up -d"
echo "   2. Run: ./scripts/seed-credentials.sh"
echo "   3. Run: ./scripts/health-check.sh"