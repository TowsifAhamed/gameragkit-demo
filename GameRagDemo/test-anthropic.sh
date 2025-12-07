#!/bin/bash

# Quick test for Anthropic provider

echo "Testing Anthropic (Claude) Provider"
echo "===================================="

# Load environment
if [ -f .env.anthropic ]; then
    export $(cat .env.anthropic | grep -v '^#' | xargs)
else
    echo "ERROR: .env.anthropic not found!"
    echo "Please copy .env.anthropic.example to .env.anthropic and add your API keys"
    exit 1
fi

# Clear database
echo "Clearing database schema..."
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;"

# Run demo
echo ""
echo "Starting Anthropic (Claude) demo..."
echo ""

timeout 300 dotnet run -- NPCs/blacksmith-anthropic.yaml
