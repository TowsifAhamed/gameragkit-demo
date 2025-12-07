#!/bin/bash

# Quick test for OpenAI provider

echo "Testing OpenAI Provider"
echo "======================="

# Load environment
if [ -f .env.openai ]; then
    export $(cat .env.openai | grep -v '^#' | xargs)
else
    echo "ERROR: .env.openai not found!"
    echo "Please copy .env.openai.example to .env.openai and add your API key"
    exit 1
fi

# Clear database
echo "Clearing database schema..."
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;"

# Run demo
echo ""
echo "Starting OpenAI demo..."
echo ""

timeout 300 dotnet run -- NPCs/blacksmith-openai.yaml
