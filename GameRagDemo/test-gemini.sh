#!/bin/bash

# Quick test for Gemini provider

echo "Testing Google Gemini Provider"
echo "==============================="

# Load environment
if [ -f .env.gemini ]; then
    export $(cat .env.gemini | grep -v '^#' | xargs)
else
    echo "ERROR: .env.gemini not found!"
    echo "Please copy .env.gemini.example to .env.gemini and add your API key"
    exit 1
fi

# Clear database
echo "Clearing database schema..."
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;"

# Run demo
echo ""
echo "Starting Gemini demo..."
echo ""

timeout 300 dotnet run -- NPCs/blacksmith-gemini.yaml
