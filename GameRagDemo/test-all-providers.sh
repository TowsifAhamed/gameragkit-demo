#!/bin/bash

# Test script for all 4 AI providers
# This script will test each provider with the same questions to compare results

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Test questions
QUESTIONS=(
    "who are you? what are you doing here?"
    "what can you make for me?"
    "is it safe near the east gate at night?"
)

echo "========================================"
echo "GameRagKit - Testing All 4 Providers"
echo "========================================"
echo ""
echo "This will test:"
echo "  1. Ollama (Local - FREE)"
echo "  2. Gemini (Cloud - FREE tier)"
echo "  3. OpenAI (Cloud - Paid)"
echo "  4. Anthropic (Cloud - Paid)"
echo ""
echo "Make sure you have:"
echo "  - PostgreSQL running"
echo "  - API keys configured in .env files"
echo "  - Ollama models pulled (llama3.2, nomic-embed-text)"
echo ""
read -p "Press ENTER to continue or Ctrl+C to cancel..."

# Function to test a provider
test_provider() {
    local provider_name=$1
    local env_file=$2
    local yaml_file=$3

    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}Testing: $provider_name${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    # Check if env file exists
    if [ ! -f "$env_file" ]; then
        echo -e "${RED}ERROR: $env_file not found!${NC}"
        echo "Please copy $env_file.example to $env_file and configure it"
        return 1
    fi

    # Load environment variables
    export $(cat $env_file | grep -v '^#' | xargs)

    # Clear the database schema for clean test
    echo -e "${YELLOW}Clearing database schema...${NC}"
    sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;" > /dev/null 2>&1

    # Create a temporary input file with test questions
    temp_input=$(mktemp)
    for question in "${QUESTIONS[@]}"; do
        echo "$question" >> $temp_input
    done
    echo "" >> $temp_input  # Empty line to quit

    # Run the demo
    echo -e "${GREEN}Running demo with $provider_name...${NC}"
    echo ""

    timeout 300 dotnet run -- $yaml_file < $temp_input

    # Clean up
    rm -f $temp_input

    echo ""
    echo -e "${GREEN}✓ $provider_name test completed${NC}"
    echo ""
    read -p "Press ENTER to continue to next provider..."
}

# Test 1: Ollama (Local)
echo ""
echo -e "${YELLOW}=== Test 1/4: Ollama (Local) ===${NC}"
echo "Checking Ollama setup..."

if ! curl -s http://localhost:11434 > /dev/null; then
    echo -e "${RED}ERROR: Ollama is not running!${NC}"
    echo "Please start Ollama: ollama serve"
    exit 1
fi

if ! ollama list | grep -q "llama3.2"; then
    echo -e "${YELLOW}Warning: llama3.2 not found, pulling now...${NC}"
    ollama pull llama3.2
fi

if ! ollama list | grep -q "nomic-embed-text"; then
    echo -e "${YELLOW}Warning: nomic-embed-text not found, pulling now...${NC}"
    ollama pull nomic-embed-text
fi

test_provider "Ollama (Local)" ".env.ollama" "NPCs/blacksmith-ollama.yaml"

# Test 2: Gemini (Free)
echo ""
echo -e "${YELLOW}=== Test 2/4: Google Gemini (Free) ===${NC}"
test_provider "Google Gemini" ".env.gemini" "NPCs/blacksmith-gemini.yaml"

# Test 3: OpenAI
echo ""
echo -e "${YELLOW}=== Test 3/4: OpenAI ===${NC}"
test_provider "OpenAI" ".env.openai" "NPCs/blacksmith-openai.yaml"

# Test 4: Anthropic
echo ""
echo -e "${YELLOW}=== Test 4/4: Anthropic (Claude) ===${NC}"
test_provider "Anthropic (Claude)" ".env.anthropic" "NPCs/blacksmith-anthropic.yaml"

# Summary
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}All Tests Completed!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Tested all 4 providers with the same questions:"
for i in "${!QUESTIONS[@]}"; do
    echo "  $((i+1)). ${QUESTIONS[$i]}"
done
echo ""
echo "You can now compare the responses from each provider."
echo ""
