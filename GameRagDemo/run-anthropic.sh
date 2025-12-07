#!/bin/bash

# Load Anthropic environment variables
if [ -f .env.anthropic ]; then
    export $(cat .env.anthropic | grep -v '^#' | xargs)
else
    echo "Error: .env.anthropic not found!"
    echo "Please copy .env.anthropic.example to .env.anthropic and add your API keys"
    exit 1
fi

# Run the demo with Anthropic configuration
dotnet run -- NPCs/blacksmith-anthropic.yaml
