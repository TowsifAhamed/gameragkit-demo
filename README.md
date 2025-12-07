# GameRagKit Demos

**Demonstration repository for [GameRagKit](https://www.nuget.org/packages/GameRagKit) (C#) and [GameRagKit-Java](https://github.com/yourusername/gameragkit-java)** - frameworks for building intelligent, context-aware NPCs in games using RAG (Retrieval-Augmented Generation).

## What is GameRagKit?

GameRagKit enables game developers to create NPCs that:
- Provide contextual, intelligent responses based on knowledge files
- Maintain consistent personalities and stay in-character
- Support multiple AI providers (OpenAI, Gemini, Anthropic, Ollama)
- Work in both C# (.NET) and Java (Minecraft) environments
- Use RAG to retrieve relevant context from knowledge bases

## Repository Structure

This repository contains two comprehensive demos:

### 1. [GameRagDemo](./GameRagDemo/) - C# / .NET Demo

Console application demonstrating GameRagKit C# library:

- **Language**: C# (.NET 8.0)
- **Package**: [GameRagKit NuGet](https://www.nuget.org/packages/GameRagKit)
- **Providers**: Ollama (local), Gemini (free), OpenAI, Anthropic (Claude)
- **Use Case**: C# game engines (Unity, Godot C#, custom engines)
- **Setup Time**: ~15 minutes (instant with Ollama - already installed!)

**[Get Started →](./GameRagDemo/README.md)**

---

### 2. [GameRagJava-Demo](./GameRagJava-Demo/) - Minecraft Integration

Minecraft Paper server plugin with AI-powered NPCs:

- **Language**: Java
- **Platform**: Minecraft (Paper server)
- **Integration**: TLauncher compatible
- **Use Case**: Minecraft servers, Java game development
- **Setup Time**: ~45 minutes

**[Get Started →](./GameRagJava-Demo/README.md)**

---

## Quick Comparison

| Feature | C# Demo | Java/Minecraft Demo |
|---------|---------|---------------------|
| **Language** | C# (.NET 8.0) | Java 17+ |
| **Platform** | Console app | Minecraft server |
| **Package** | NuGet | Maven/Gradle |
| **AI Providers** | OpenAI, Gemini | Any (via endpoint) |
| **Interaction** | Terminal-based | In-game chat |
| **Best For** | Learning, C# integration | Minecraft, visual demo |
| **Complexity** | Simple | Medium |

## Common Prerequisites

Both demos require:

1. **Docker** (for PostgreSQL + pgvector)
   ```bash
   docker --version
   ```

2. **PostgreSQL with pgvector** (vector database)
   ```bash
   docker run -d \
     --name gamerag-postgres \
     -e POSTGRES_USER=rag \
     -e POSTGRES_PASSWORD=gamerag123 \
     -e POSTGRES_DB=gamerag \
     -p 5432:5432 \
     pgvector/pgvector:pg16
   ```

Run this **once** - both demos can share the database.

## Demo NPC: Blacksmith Bram

Both demos feature the same character for consistent comparison:

**Name:** Bram
**Role:** Town blacksmith in Riverton
**Personality:** Practical, trustworthy, busy
**Knowledge:**
- Weapons and armor crafting
- Town of Riverton lore
- Goblin raids near the East Gate
- Local politics and factions

### Example Interactions

**Question:** "What can you make for me?"

**Dumb NPC (keyword matching):**
> "I sell swords and weapons."

**Smart NPC (GameRagKit with RAG):**
> "Ah, well now, I can craft ye a fine blade - swords, daggers, axes if that's yer fancy. Got shields too, sturdy ones. And if yer boots or armor need mendin', I can handle that. Just tell me what ye need, and I'll see what I can do."

---

**Question:** "Is it safe near the East Gate at night?"

**Dumb NPC:**
> "The gate is over there."

**Smart NPC:**
> "I wouldn't recommend it, friend. Those goblins have been skulking about the East Gate after dark. The guards have doubled their watch, but even so, it's not the safest place to be wandering once the sun sets."

## Architecture

### C# Demo Architecture

```
┌─────────────────┐
│ Console App     │
│ (Program.cs)    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   GameRagKit    │
│   C# Library    │
│   (NuGet)       │
└────────┬────────┘
         │
    ┌────┴────┐
    ▼         ▼
┌─────────┐ ┌──────────────┐
│   AI    │ │ PostgreSQL + │
│Provider │ │  pgvector    │
│(OpenAI/ │ │              │
│ Gemini) │ │              │
└─────────┘ └──────────────┘
```

### Java/Minecraft Demo Architecture

```
┌─────────────────┐
│  Minecraft      │
│  Client         │
│  (TLauncher)    │
└────────┬────────┘
         │
    Multiplayer
    Connection
         │
┌────────▼─────────────────┐
│  Paper Server            │
│  ┌────────────────────┐  │
│  │ MCGameRagDemo      │  │
│  │ Plugin (Java)      │  │
│  └──────────┬─────────┘  │
└─────────────┼────────────┘
              │
              ▼
┌──────────────────────────┐
│  GameRagKit Endpoint     │
│  (HTTP/gRPC)             │
└──────────┬───────────────┘
           │
      ┌────┴────┐
      ▼         ▼
  ┌─────────┐ ┌──────────┐
  │   AI    │ │PostgreSQL│
  │Provider │ │+pgvector │
  └─────────┘ └──────────┘
```

## Key Features Demonstrated

### RAG (Retrieval-Augmented Generation)

Both demos showcase the complete RAG pipeline:

1. **Chunking**: Knowledge files split into searchable segments
2. **Embeddings**: Text converted to vector representations
3. **Similarity Search**: Find relevant context for queries
4. **Augmented Prompts**: Inject retrieved context into AI prompts
5. **Contextual Responses**: AI generates answers using knowledge base

### Multi-Provider Support

**C# Demo** directly supports:
- OpenAI (GPT models)
- Google Gemini (free tier available)

**Java Demo** supports any provider via GameRagKit endpoint:
- OpenAI, Gemini, Anthropic, Ollama
- Works through HTTP/gRPC communication

### Configuration-Driven NPCs

Define NPCs via simple YAML files:

```yaml
persona:
  id: blacksmith-riverton
  system_prompt: >
    You are Bram, the town blacksmith of Riverton...
  traits: [practical, trustworthy, busy]

rag:
  sources:
    - file: world/town-riverton.md
    - file: npc/blacksmith/notes.txt
  chunk_size: 450
  overlap: 60
  top_k: 4

providers:
  cloud:
    provider: openai
    chat_model: gpt-4o-mini
    embed_model: text-embedding-3-small
```

## Getting Started

### Option 1: C# Demo (Quickest)

1. Install [.NET 8.0 SDK](https://dotnet.microsoft.com/download)
2. Start PostgreSQL (see command above)
3. Get an API key ([Gemini FREE](https://makersuite.google.com/app/apikey) or [OpenAI](https://platform.openai.com/api-keys))
4. Follow the [C# Demo README](./GameRagDemo/README.md)

**Time**: ~15 minutes

### Option 2: Minecraft Demo (Most Fun)

1. Install Java 17+, Docker, Ollama (or already on this laptop)
2. Follow the detailed [Setup Guide](./GameRagJava-Demo/SETUP-GUIDE.md)
3. Connect with TLauncher and interact with NPCs in-game

**Time**: ~45 minutes

## AI Provider Options

| Provider | C# Demo | Java Demo | Cost | Quality | Notes |
|----------|---------|-----------|------|---------|-------|
| **Ollama** | ✅ Direct | ✅ Via endpoint | FREE | Good | Already installed! |
| **Gemini** | ✅ Direct | ✅ Via endpoint | FREE* | Very Good | Free tier available |
| **OpenAI** | ✅ Direct | ✅ Via endpoint | $$$ | Excellent | Industry standard |
| **Anthropic** | ✅ Direct | ✅ Via endpoint | $$$  | Outstanding | Premium quality |

*Gemini free tier: 15 RPM, 1M TPM, 1500 RPD

## Example Questions to Try

Test the NPCs with these questions:

### Basic Information
```
What can you make for me?
What are your prices?
What's your name?
```

### Contextual Knowledge (Tests RAG)
```
Is it safe near the East Gate at night?
Tell me about the goblin raids
What's happening in Riverton?
Who is the mayor?
```

### Character Consistency
```
Are you busy right now?
Do you know the town guard?
Can you teach me blacksmithing?
What do you think about the war?
```

Compare responses between **Dumb NPC** (keyword matching) and **Smart NPC** (GameRagKit RAG)!

## Project Files

```
gameragkit-demo/
├── README.md                          # This file
│
├── GameRagDemo/                       # C# demo
│   ├── README.md                      # C# setup guide
│   ├── Program.cs                     # Demo application
│   ├── GameRagDemo.csproj             # .NET project
│   ├── NPCs/                          # NPC configurations
│   │   ├── blacksmith-openai.yaml
│   │   └── blacksmith-gemini.yaml
│   ├── world/                         # World knowledge
│   │   └── town-riverton.md
│   ├── npc/                           # NPC knowledge
│   │   └── blacksmith/notes.txt
│   ├── .env.openai.example
│   └── .env.gemini.example
│
└── GameRagJava-Demo/                  # Java/Minecraft demo
    ├── README.md                      # Overview
    ├── SETUP-GUIDE.md                 # Step-by-step setup
    ├── MODPACK-GUIDE.md               # TLauncher distribution
    ├── server/                        # Paper server location
    └── modpack/                       # Modpack files
```

## Troubleshooting

### Database Connection Failed

```bash
# Check if PostgreSQL is running
docker ps | grep gamerag-postgres

# Restart if needed
docker restart gamerag-postgres

# View logs
docker logs gamerag-postgres
```

### Embedding Dimension Mismatch

Different providers use different embedding dimensions:
- **OpenAI**: 1536
- **Gemini**: 768

If switching providers, clear the database:
```bash
docker exec -it gamerag-postgres psql -U rag -d gamerag \
  -c "DROP TABLE IF EXISTS embeddings;"
```

### API Key Errors

Make sure your `.env.*` file:
- Exists (copied from `.env.*.example`)
- Has valid API key
- Has no extra quotes or spaces

```bash
cat .env.openai
# Should show: API_KEY=sk-your-key-here
```

## Use Cases

### C# Game Development

- **Unity** - Integrate GameRagKit for intelligent NPCs
- **Godot (C#)** - Dynamic dialogue systems
- **Custom Engines** - Plug-and-play NPC intelligence
- **Prototyping** - Quick NPC demos without hardcoded dialogue

### Java/Minecraft

- **Minecraft Servers** - Add AI NPCs to any Paper server
- **Quests** - Dynamic quest-giving NPCs
- **Modpacks** - Distribute as TLauncher modpack
- **Education** - Teach AI/RAG concepts in-game

### General Game Development

- Test different AI providers before production
- Compare quality vs cost tradeoffs
- Build demos for publishers/investors
- Create dynamic narratives

## Documentation

- **[C# Demo README](./GameRagDemo/README.md)** - Complete C# setup and usage
- **[Java Demo README](./GameRagJava-Demo/README.md)** - Minecraft overview
- **[Java Setup Guide](./GameRagJava-Demo/SETUP-GUIDE.md)** - Step-by-step Minecraft setup
- **[Modpack Guide](./GameRagJava-Demo/MODPACK-GUIDE.md)** - TLauncher distribution
- **[GameRagKit NuGet](https://www.nuget.org/packages/GameRagKit)** - C# package
- **[GameRagKit GitHub](https://github.com/yourusername/gameragkit)** - Source code

## Contributing

Found an issue or want to improve these demos?

- **C# issues**: [GameRagKit repository](https://github.com/yourusername/gameragkit/issues)
- **Java issues**: [GameRagKit-Java repository](https://github.com/yourusername/gameragkit-java/issues)
- **Demo improvements**: Submit a PR to this repository

## Roadmap

Planned additions:

- [ ] Anthropic (Claude) support for C# demo
- [ ] Ollama (local) support for C# demo
- [ ] Unity integration example
- [ ] Godot (C#) integration example
- [ ] Advanced Minecraft features (quests, trading)
- [ ] Voice input/output demos
- [ ] Multiplayer scenarios with persistent memory

## License

MIT License - see [LICENSE](./LICENSE) file for details.

Free to use, modify, and distribute. Attribution appreciated but not required.

## Links

- **GameRagKit (C#)**: [NuGet Package](https://www.nuget.org/packages/GameRagKit)
- **GameRagKit Source**: [GitHub](https://github.com/yourusername/gameragkit)
- **GameRagKit-Java**: [GitHub](https://github.com/yourusername/gameragkit-java)
- **This Demo Repo**: [GitHub](https://github.com/yourusername/gameragkit-demos)

## Acknowledgments

Built with:
- [pgvector](https://github.com/pgvector/pgvector) - Vector similarity search for PostgreSQL
- [Paper](https://papermc.io/) - High-performance Minecraft server
- [TLauncher](https://tlauncher.org/) - Minecraft launcher

AI Providers:
- [OpenAI](https://openai.com/) - GPT models
- [Google Gemini](https://ai.google.dev/) - Gemini models (FREE tier!)
- [Ollama](https://ollama.ai/) - Local LLM runtime

---

**Ready to build intelligent NPCs?** Choose a demo above and get started!

- **Want to try C#?** → [GameRagDemo README](./GameRagDemo/README.md)
- **Want to try Minecraft?** → [GameRagJava-Demo SETUP](./GameRagJava-Demo/SETUP-GUIDE.md)
