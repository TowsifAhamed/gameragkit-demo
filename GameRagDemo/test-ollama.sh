#!/bin/bash

# Quick test for Ollama provider

echo "Testing Ollama (Local) Provider"
echo "================================"

# Check Ollama is running
if ! curl -s http://localhost:11434 > /dev/null; then
    echo "ERROR: Ollama is not running!"
    echo "Please start Ollama: ollama serve"
    exit 1
fi

# Check models
if ! ollama list | grep -q "llama3.2"; then
    echo "Pulling llama3.2..."
    ollama pull llama3.2
fi

if ! ollama list | grep -q "nomic-embed-text"; then
    echo "Pulling nomic-embed-text..."
    ollama pull nomic-embed-text
fi

# Load environment
if [ -f .env.ollama ]; then
    export $(cat .env.ollama | grep -v '^#' | xargs)
else
    echo "ERROR: .env.ollama not found!"
    exit 1
fi

# Clear database
echo "Clearing database schema..."
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;"

# Run demo
echo ""
echo "Starting Ollama demo..."
echo "Note: First response will be slow as model loads"
echo ""

timeout 600 dotnet run -- NPCs/blacksmith-ollama.yaml
