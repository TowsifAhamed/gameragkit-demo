# Testing All Providers

This guide helps you test all 4 AI providers to verify everything works correctly.

## Quick Commands

### Test Individual Providers

```bash
# Test Ollama (local, no API key needed)
./test-ollama.sh

# Test Gemini (free tier)
./test-gemini.sh

# Test OpenAI (paid)
./test-openai.sh

# Test Anthropic (paid)
./test-anthropic.sh
```

### Test All Providers Automatically

```bash
# Run all 4 providers sequentially with the same questions
./test-all-providers.sh
```

## Manual Testing Format

If you prefer the manual command format like your example:

### Ollama Test

```bash
cd "/home/tlabib/Documents/github/gameragkit demo/GameRagDemo" && \
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;" && \
export PROVIDER=ollama && \
export ENDPOINT="http://localhost:11434" && \
export CONNECTION_STRING="Server=localhost;Port=5432;Database=gamerag;User Id=rag;Password=gamerag123;" && \
export EMBED_DIMS=768 && \
timeout 600 dotnet run -- NPCs/blacksmith-ollama.yaml
```

### Gemini Test

```bash
cd "/home/tlabib/Documents/github/gameragkit demo/GameRagDemo" && \
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;" && \
export PROVIDER=gemini && \
export API_KEY="your-gemini-api-key" && \
export ENDPOINT="https://generativelanguage.googleapis.com/" && \
export CONNECTION_STRING="Server=localhost;Port=5432;Database=gamerag;User Id=rag;Password=gamerag123;" && \
export EMBED_DIMS=768 && \
timeout 300 dotnet run -- NPCs/blacksmith-gemini.yaml
```

### OpenAI Test

```bash
cd "/home/tlabib/Documents/github/gameragkit demo/GameRagDemo" && \
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;" && \
export PROVIDER=openai && \
export API_KEY="sk-proj-..." && \
export ENDPOINT="https://api.openai.com/" && \
export CONNECTION_STRING="Server=localhost;Port=5432;Database=gamerag;User Id=rag;Password=gamerag123;" && \
export EMBED_DIMS=1536 && \
timeout 300 dotnet run -- NPCs/blacksmith-openai.yaml
```

### Anthropic Test

```bash
cd "/home/tlabib/Documents/github/gameragkit demo/GameRagDemo" && \
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;" && \
export PROVIDER=anthropic && \
export API_KEY="sk-ant-..." && \
export ENDPOINT="https://api.anthropic.com/" && \
export EMBED_PROVIDER=voyage && \
export EMBED_API_KEY="pa-..." && \
export CONNECTION_STRING="Server=localhost;Port=5432;Database=gamerag;User Id=rag;Password=gamerag123;" && \
export EMBED_DIMS=1024 && \
timeout 300 dotnet run -- NPCs/blacksmith-anthropic.yaml
```

## Test Questions

Use these questions to test each provider:

1. **Who are you? What are you doing here?**
   - Tests: Character identity, context awareness

2. **What can you make for me?**
   - Tests: Domain knowledge (blacksmith skills)

3. **Is it safe near the East Gate at night?**
   - Tests: World knowledge retrieval, contextual responses

## Expected Output Format

You should see output like this:

```
DROP SCHEMA
CREATE SCHEMA
=== GameRagKit NPC Demo ===
Comparing a dumb script-only NPC vs a GameRagKit NPC.

Ask things like:
  - "What time do you close the forge?"
  - "Is it safe near the East Gate at night?"
  - "How can I prepare for the goblin raids?"
Press ENTER on an empty line to quit.

[DEBUG] YAML file read successfully. Length: 739 bytes
[DEBUG] Attempting to deserialize...
[DEBUG] YAML deserialized successfully!
[DEBUG] Persona ID: blacksmith-riverton

Player> who are you? what are you doing here?
Dumb NPC> I'm just a blacksmith. I hammer metal, that's all.
Smart NPC> I'm Bram, the blacksmith of Riverton. I'm busy shaping metal into weapons and armor. The goblin raids have made it urgent. Need to be ready. What can I do for you?

Player> what can you make for me?
Dumb NPC> I'm just a blacksmith. I hammer metal, that's all.
Smart NPC> Bram: I can forge swords, axes, and shields. I also make armor and tools. What do you need?

Player> is it safe near the east gate at night?
Dumb NPC> The gate is over there.
Smart NPC> Not safer, I'm afraid. Goblin raids have been frequent. Best to stay alert. Keep your weapons close. If you need armor or a blade, I can help.
```

## What to Verify

For each provider, check:

### ✅ Startup
- [ ] PostgreSQL connection successful
- [ ] YAML config loaded correctly
- [ ] Persona ID displays: `blacksmith-riverton`

### ✅ Indexing
- [ ] Knowledge files read successfully
- [ ] Embeddings generated
- [ ] Vector database populated

### ✅ Responses
- [ ] Dumb NPC gives generic responses
- [ ] Smart NPC stays in-character (as Bram)
- [ ] Smart NPC uses context from knowledge files
- [ ] Smart NPC mentions:
  - Riverton (location awareness)
  - East Gate (world knowledge)
  - Goblin raids (contextual awareness)
  - Weapons/armor (domain expertise)

### ✅ Performance
- **Ollama**: First response 30-60s (model loading), then 5-15s
- **Gemini**: 1-3 seconds per response
- **OpenAI**: 1-3 seconds per response
- **Anthropic**: 1-3 seconds per response

## Comparison Matrix

After testing all 4, compare:

| Aspect | Ollama | Gemini | OpenAI | Anthropic |
|--------|--------|--------|--------|-----------|
| **Setup** | Easy (no API key) | Easy (free key) | Easy | Medium (2 keys) |
| **Speed** | Slow first time | Very fast | Fast | Fast |
| **Quality** | Good | Very good | Excellent | Outstanding |
| **Character** | Decent | Good | Excellent | Excellent |
| **Context** | Good | Very good | Excellent | Outstanding |
| **Cost** | FREE | FREE | $0.001-0.01 | $0.003-0.015 |

## Troubleshooting

### Ollama Issues

**Error: Ollama not running**
```bash
ollama serve
```

**Error: Model not found**
```bash
ollama pull llama3.2
ollama pull nomic-embed-text
```

**Slow responses**
- Normal for first response (model loading)
- Check `nvidia-smi` if you have GPU

### Gemini/OpenAI/Anthropic Issues

**Error: Invalid API key**
```bash
# Check your .env file
cat .env.gemini
cat .env.openai
cat .env.anthropic
```

**Error: Rate limit**
- Wait 1 minute
- Check your API quota in provider console

### Database Issues

**Error: Cannot connect to PostgreSQL**
```bash
# Check if running
docker ps | grep gamerag-postgres

# Restart
docker restart gamerag-postgres
```

**Error: Embedding dimension mismatch**
```bash
# Clear database and use correct EMBED_DIMS
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;"
```

## Next Steps

After successful testing:

1. **Compare quality** - Which provider gave best responses?
2. **Compare speed** - Which was fastest for your needs?
3. **Compare cost** - Is free tier sufficient or worth paying?
4. **Choose for production** - Based on your requirements

## Automated Testing Script

The `test-all-providers.sh` script will:
1. Test each provider sequentially
2. Use the same 3 questions for all
3. Clear database between tests
4. Show results side-by-side

Run it with:
```bash
./test-all-providers.sh
```

This is perfect for regression testing when updating GameRagKit or NPC configs.
