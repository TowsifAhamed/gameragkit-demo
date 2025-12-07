# GameRagKit C# Demo

This demo showcases [GameRagKit](https://www.nuget.org/packages/GameRagKit) - a C# RAG (Retrieval-Augmented Generation) framework for building intelligent NPCs in games.

## What This Demo Does

The demo compares two NPC implementations:
- **Dumb NPC**: Uses simple keyword matching (like traditional game NPCs)
- **Smart NPC**: Uses GameRagKit with RAG to provide contextual, intelligent responses

You'll interact with a blacksmith NPC named Bram in the fictional town of Riverton. The Smart NPC retrieves relevant information from knowledge files and generates appropriate in-character responses.

## Supported AI Providers

This demo supports **4 different AI providers** - try them all and compare!

| Provider | API Key Required | Cost | Speed | Quality | Best For |
|----------|------------------|------|-------|---------|----------|
| **Ollama** | ❌ No | FREE | Slower | Good | Privacy, learning, offline |
| **Gemini** | ✅ Yes (Free tier!) | FREE* | Very Fast | Very Good | Development, testing |
| **OpenAI** | ✅ Yes | $$ | Fast | Excellent | Production |
| **Anthropic** | ✅ Yes (2 keys) | $$$ | Fast | Outstanding | Premium quality |

*Gemini free tier: 15 RPM, 1M TPM, 1500 RPD

**Note**: Ollama is already installed on this laptop, so you can test it immediately without any API keys!

## Architecture

```
GameRagDemo/
├── Program.cs                     # Main demo application
├── ConfigWrappers.cs              # Configuration helpers
├── GameRagDemo.csproj             # .NET project file
├── NPCs/                          # NPC configuration files
│   ├── blacksmith.yaml            # Default config
│   ├── blacksmith-openai.yaml     # OpenAI (GPT) config
│   ├── blacksmith-gemini.yaml     # Google Gemini config
│   ├── blacksmith-anthropic.yaml  # Anthropic (Claude) config
│   └── blacksmith-ollama.yaml     # Ollama (local) config
├── world/                         # World knowledge files
│   └── town-riverton.md
├── npc/                           # NPC-specific knowledge
│   └── blacksmith/
│       └── notes.txt
├── run-openai.sh                  # Quick start (OpenAI)
├── run-gemini.sh                  # Quick start (Gemini)
├── run-anthropic.sh               # Quick start (Anthropic)
├── run-ollama.sh                  # Quick start (Ollama)
├── .env.openai.example            # OpenAI config template
├── .env.gemini.example            # Gemini config template
├── .env.anthropic.example         # Anthropic config template
└── .env.ollama.example            # Ollama config template
```

## Prerequisites

1. **.NET 8.0 SDK**
   ```bash
   dotnet --version  # Should show 8.0 or higher
   ```
   Download from [dotnet.microsoft.com](https://dotnet.microsoft.com/download)

2. **Docker** (for PostgreSQL with pgvector)
   ```bash
   docker --version
   ```
   Download from [docker.com](https://www.docker.com/get-started)

3. **GameRagKit Package** (referenced locally or via NuGet)
   - Local: Project references `../../GameRagKit/src/GameRagKit/GameRagKit.csproj`
   - NuGet: https://www.nuget.org/packages/GameRagKit

4. **AI Provider** (choose one or try all):
   - **Ollama** (Local) - Already installed on this laptop! No API key needed
   - **Google Gemini** - [Free tier API key](https://makersuite.google.com/app/apikey)
   - **OpenAI** - [API key](https://platform.openai.com/api-keys) (paid)
   - **Anthropic** - [Claude API key](https://console.anthropic.com/) (paid)

## Quick Start

### 1. Set Up PostgreSQL with pgvector

```bash
docker run -d \
  --name gamerag-postgres \
  -e POSTGRES_USER=rag \
  -e POSTGRES_PASSWORD=gamerag123 \
  -e POSTGRES_DB=gamerag \
  -p 5432:5432 \
  pgvector/pgvector:pg16
```

Verify it's running:
```bash
docker ps | grep gamerag-postgres
```

### 2. Navigate to Demo Directory

```bash
cd GameRagDemo
```

### 3. Configure Environment

**For Ollama (Local - No API Key!):**
```bash
# Make sure Ollama is running
ollama serve &

# Pull required models (if not already installed)
ollama pull llama3.2
ollama pull nomic-embed-text

# Copy config
cp .env.ollama.example .env.ollama
# No API key needed!
```

**For Gemini (Free Tier):**
```bash
cp .env.gemini.example .env.gemini
nano .env.gemini  # Add your Gemini API key
```

**For OpenAI:**
```bash
cp .env.openai.example .env.openai
nano .env.openai  # Add your OpenAI API key
```

**For Anthropic (Claude):**
```bash
cp .env.anthropic.example .env.anthropic
nano .env.anthropic  # Add your Anthropic & Voyage/OpenAI API keys
```

### 4. Run the Demo

**With Ollama (Local - Fastest Setup!):**
```bash
chmod +x run-ollama.sh
./run-ollama.sh
```

Or manually:
```bash
dotnet run -- NPCs/blacksmith-ollama.yaml
```

**With Gemini (Free Tier):**
```bash
chmod +x run-gemini.sh
./run-gemini.sh
```

Or manually:
```bash
dotnet run -- NPCs/blacksmith-gemini.yaml
```

**With OpenAI:**
```bash
chmod +x run-openai.sh
./run-openai.sh
```

Or manually:
```bash
dotnet run -- NPCs/blacksmith-openai.yaml
```

**With Anthropic (Claude):**
```bash
chmod +x run-anthropic.sh
./run-anthropic.sh
```

Or manually:
```bash
dotnet run -- NPCs/blacksmith-anthropic.yaml
```

## Example Interactions

```
Player> What can you make for me?
Dumb NPC> I sell swords and weapons.
Smart NPC> Ah, well now, I can craft ye a fine blade - swords, daggers, axes if that's yer fancy. Got shields too, sturdy ones. And if yer boots or armor need mendin', I can handle that. Just tell me what ye need, and I'll see what I can do.

Player> Is it safe near the East Gate at night?
Dumb NPC> The gate is over there.
Smart NPC> I wouldn't recommend it, friend. Those goblins have been skulking about the East Gate after dark. The guards have doubled their watch, but even so, it's not the safest place to be wandering once the sun sets.

Player> How can I prepare for the goblin raids?
Dumb NPC> Goblins are dangerous, be careful.
Smart NPC> Smart thinking. First off, make sure yer armor's in good shape - I can help with that. A sturdy blade wouldn't hurt either. Don't venture near the East Gate alone at night, that's where they've been hitting hardest. Keep yer supplies stocked, and when ye hear the alarm bells, head straight for the town square.
```

## How It Works

### 1. Indexing Phase (`EnsureIndexAsync`)

When you first run the demo:
1. Reads knowledge files from `world/` and `npc/` directories
2. Chunks the text into manageable pieces (default: 450 chars with 60 char overlap)
3. Generates embeddings using the configured AI provider
4. Stores embeddings in PostgreSQL with pgvector extension

### 2. Query Phase (`AskAsync`)

When you ask a question:
1. Your question is converted to an embedding
2. The system retrieves the top-K most relevant chunks from the vector database (default: top 4)
3. A prompt is constructed with:
   - The NPC's persona and system prompt
   - Retrieved context from knowledge files
   - Your question
4. The prompt is sent to the AI provider for response generation
5. The NPC responds in-character with contextually relevant information

## Configuration

### Environment Variables

**Required variables** (in `.env.openai` or `.env.gemini`):

| Variable | Description | Example |
|----------|-------------|---------|
| `PROVIDER` | AI provider (`openai` or `gemini`) | `openai` |
| `API_KEY` | Your AI provider API key | `sk-...` or `AIzaSy...` |
| `ENDPOINT` | AI provider endpoint URL | `https://api.openai.com/` |
| `CONNECTION_STRING` | PostgreSQL connection string | `Server=localhost;Port=5432;...` |
| `EMBED_DIMS` | Embedding dimensions | `1536` (OpenAI) or `768` (Gemini) |

### Provider-Specific Configurations

**Ollama (Local):**
- Embedding Dimensions: **768**
- Chat Model: `llama3.2` (or `llama3.1:8b`, `mistral`, etc.)
- Embed Model: `nomic-embed-text`
- Cost: **FREE** (runs locally)
- Speed: Slower than cloud, but private and unlimited

**Google Gemini:**
- Embedding Dimensions: **768**
- Chat Model: `gemini-2.0-flash-exp` (configurable in YAML)
- Embed Model: `text-embedding-004`
- Cost: **FREE** tier available (15 RPM, 1M TPM, 1500 RPD)
- Speed: Very fast

**OpenAI:**
- Embedding Dimensions: **1536**
- Chat Model: `gpt-4o-mini` (configurable in YAML)
- Embed Model: `text-embedding-3-small`
- Cost: ~$0.001-0.01 per conversation
- Speed: Fast

**Anthropic (Claude):**
- Embedding Dimensions: **1024** (Voyage AI) or **1536** (OpenAI)
- Chat Model: `claude-3-5-sonnet-20241022`
- Embed Model: `voyage-2` (or OpenAI embeddings)
- Cost: ~$0.003-0.015 per conversation
- Speed: Fast
- Note: Requires separate embedding provider

### NPC Configuration (YAML)

Example `blacksmith-openai.yaml`:

```yaml
persona:
  id: blacksmith-riverton
  system_prompt: >
    You are Bram, the town blacksmith of Riverton.
    You speak in short, practical sentences and you know a lot about
    weapons, armor, and the recent goblin raids near the east gate.
    You are friendly but busy. Stay in-character as Bram.
  traits: [practical, trustworthy, busy]
  style: grounded fantasy tone
  region_id: riverton-town
  faction_id: town-crafters

rag:
  sources:
    - file: world/town-riverton.md
    - file: npc/blacksmith/notes.txt
  chunk_size: 450
  overlap: 60
  top_k: 4

providers:
  routing:
    mode: cloud-only
  cloud:
    provider: openai
    chat_model: gpt-4o-mini
    embed_model: text-embedding-3-small
    endpoint: https://api.openai.com/
```

## Troubleshooting

### PostgreSQL Connection Issues

```bash
# Check if container is running
docker ps | grep gamerag-postgres

# View logs
docker logs gamerag-postgres

# Restart container
docker restart gamerag-postgres
```

### Embedding Dimension Mismatch

Make sure your `EMBED_DIMS` environment variable matches your provider:
- **Ollama**: `EMBED_DIMS=768`
- **Gemini**: `EMBED_DIMS=768`
- **OpenAI**: `EMBED_DIMS=1536`
- **Anthropic** (Voyage): `EMBED_DIMS=1024`
- **Anthropic** (OpenAI embeddings): `EMBED_DIMS=1536`

If you switch providers with different dimensions, clear the database:
```bash
docker exec -it gamerag-postgres psql -U rag -d gamerag -c "DROP TABLE IF EXISTS embeddings;"
```

### API Key Errors

Verify your `.env.*` file:
```bash
cat .env.openai
# or
cat .env.gemini
```

Ensure:
- File exists
- API_KEY is set correctly
- No extra quotes around the key
- No spaces around `=`

### Build Errors

If using local GameRagKit reference, ensure the path is correct:
```xml
<ProjectReference Include="../../GameRagKit/src/GameRagKit/GameRagKit.csproj" />
```

Or switch to NuGet package:
```xml
<PackageReference Include="GameRagKit" Version="0.0.0-ci.7" />
```

### Rate Limit Errors (429)

**OpenAI:**
- Wait a few minutes for API quota to refresh
- Check your API key quota/billing in OpenAI console
- Consider upgrading your tier

**Gemini:**
- Free tier: 15 requests per minute
- Wait a minute for quota to refresh
- Very generous free tier for development

## Customization

### Creating Your Own NPC

1. Create a new YAML file in `NPCs/`:

```yaml
persona:
  id: your-npc-id
  system_prompt: >
    You are [name], a [role] in [location].
    [Personality traits and instructions]
  traits: [trait1, trait2]
  style: your preferred style

rag:
  sources:
    - file: world/your-world.md
    - file: npc/your-npc/notes.txt
  chunk_size: 450
  overlap: 60
  top_k: 4

providers:
  routing:
    mode: cloud-only
  cloud:
    provider: openai  # or gemini
    chat_model: gpt-4o-mini
    embed_model: text-embedding-3-small
    endpoint: https://api.openai.com/
```

2. Add knowledge files referenced in `sources`

3. Run with your config:
```bash
dotnet run -- NPCs/your-npc.yaml
```

### Adding Knowledge

Add markdown or text files to:
- `world/` for world/setting information
- `npc/your-npc/` for character-specific knowledge

Reference them in your NPC's YAML `rag.sources` section.

### Using Different Models

Edit the NPC YAML file:

**OpenAI:**
```yaml
cloud:
  chat_model: gpt-4o        # More capable, more expensive
  # or gpt-4-turbo
  # or gpt-4o-mini (default, balanced)
```

**Gemini:**
```yaml
cloud:
  chat_model: gemini-2.0-flash-exp           # Fast (default)
  # or gemini-1.5-pro                         # More capable
  # or gemini-2.0-flash-thinking-exp          # Experimental reasoning
```

## Using GameRagKit NuGet Package

To use the published NuGet package instead of local project reference:

Edit `GameRagDemo.csproj`:

```xml
<ItemGroup>
  <!-- Remove ProjectReference -->
  <!-- <ProjectReference Include="../../GameRagKit/src/GameRagKit/GameRagKit.csproj" /> -->

  <!-- Add PackageReference -->
  <PackageReference Include="GameRagKit" Version="0.0.0-ci.7" />
</ItemGroup>
```

Then restore packages:
```bash
dotnet restore
```

## Comparing Providers

Try the same questions across all 4 providers to compare:

```bash
# Test with Ollama (local, free)
./run-ollama.sh

# Test with Gemini (cloud, free)
./run-gemini.sh

# Test with OpenAI (cloud, paid)
./run-openai.sh

# Test with Anthropic (cloud, premium)
./run-anthropic.sh
```

Ask the same questions to each and compare:
- **Response quality**: How detailed and accurate?
- **Response speed**: How fast does it reply?
- **Character consistency**: Does it stay in-character?
- **Contextual awareness**: Does it use the knowledge base well?

## Next Steps

- Try all 4 providers to compare quality, speed, and cost
- Create your own NPCs with different personalities
- Add more knowledge files to expand the NPC's context
- Integrate GameRagKit into your C# game project (Unity, Godot, etc.)
- Explore the [GameRagKit-Java Demo](../GameRagJava-Demo/) for Minecraft integration

## Resources

- [GameRagKit NuGet Package](https://www.nuget.org/packages/GameRagKit)
- [GameRagKit GitHub](https://github.com/yourusername/gameragkit)
- [Google Gemini API](https://ai.google.dev/)
- [OpenAI API](https://platform.openai.com/)
- [pgvector](https://github.com/pgvector/pgvector)

## License

MIT License - See repository LICENSE file for details
