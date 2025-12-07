#!/bin/bash

# Check if Ollama is running
if ! curl -s http://localhost:11434 > /dev/null; then
    echo "Error: Ollama is not running!"
    echo "Please start Ollama first:"
    echo "  ollama serve"
    exit 1
fi

# Check if required models are installed
echo "Checking Ollama models..."
if ! ollama list | grep -q "llama3.2"; then
    echo "Warning: llama3.2 model not found"
    echo "Pulling llama3.2 (this may take a few minutes)..."
    ollama pull llama3.2
fi

if ! ollama list | grep -q "nomic-embed-text"; then
    echo "Warning: nomic-embed-text model not found"
    echo "Pulling nomic-embed-text..."
    ollama pull nomic-embed-text
fi

# Load Ollama environment variables
if [ -f .env.ollama ]; then
    export $(cat .env.ollama | grep -v '^#' | xargs)
else
    echo "Error: .env.ollama not found!"
    echo "Please copy .env.ollama.example to .env.ollama"
    exit 1
fi

echo ""
echo "=== Running GameRagKit with Ollama (Local Models) ==="
echo "Note: First response may be slow as model loads into memory"
echo ""

# Run the demo with Ollama configuration
dotnet run -- NPCs/blacksmith-ollama.yaml
