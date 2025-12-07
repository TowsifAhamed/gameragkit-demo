# GameRagKit Java - Minecraft Demo

This demo showcases **GameRagKit-Java** integration with **Minecraft** via a Paper server plugin, creating intelligent NPCs powered by AI that can interact with players using RAG (Retrieval-Augmented Generation).

## What This Demo Does

This demo creates a **Minecraft server plugin** that:
- Adds AI-powered NPCs to your Minecraft world
- NPCs can answer questions using context from knowledge files
- Responds in-character with relevant, contextual information
- Works with TLauncher for easy local testing
- Can be packaged as a modpack for distribution

### Example NPC: Blacksmith Bram

Players can interact with an NPC blacksmith who:
- Knows about the server world and lore
- Can answer questions about crafting, quests, and the world
- Maintains consistent personality and in-character responses
- Uses GameRagKit to retrieve relevant information

## Architecture Overview

```
┌─────────────────┐
│  Minecraft      │
│  (TLauncher)    │
│  Client         │
└────────┬────────┘
         │
    Multiplayer
    Connection
         │
┌────────▼────────────────────────┐
│  Paper Server (localhost:25565) │
│  ┌──────────────────────────┐  │
│  │ MCGameRagDemo Plugin     │  │
│  │ (GameRagKit-Java)        │  │
│  └──────────┬───────────────┘  │
└─────────────┼──────────────────┘
              │
     ┌────────▼────────┐
     │  GameRagKit     │
     │  Endpoint       │
     │ (port 5280)     │
     └────────┬────────┘
              │
     ┌────────▼────────┐
     │  PostgreSQL     │
     │  + pgvector     │
     └─────────────────┘
```

## Prerequisites

### Already Installed on This Laptop

- **Java 17+** (required for Paper server)
- **TLauncher** (Minecraft launcher)
- **Ollama** (for local AI models)

Verify:
```bash
java -version          # Should show 17 or higher
ollama --version       # Should be installed
```

### You'll Need to Install

1. **Docker** (for PostgreSQL)
   ```bash
   docker --version
   ```

2. **Gradle** (for building the plugin)
   ```bash
   ./gradlew --version  # Uses wrapper, no global install needed
   ```

## Quick Start Guide

### Step 1: Start Required Services

#### 1.1 Start PostgreSQL

```bash
docker run -d \
  --name gamerag-postgres \
  -e POSTGRES_USER=rag \
  -e POSTGRES_PASSWORD=gamerag123 \
  -e POSTGRES_DB=gamerag \
  -p 5432:5432 \
  pgvector/pgvector:pg16
```

#### 1.2 Start Ollama and Pull Models

```bash
# Ollama should already be running, but verify
ollama serve &

# Pull required models (if not already downloaded)
ollama pull llama3.2          # For chat
ollama pull nomic-embed-text  # For embeddings
```

#### 1.3 Start GameRagKit Endpoint

```bash
# Navigate to your gameragkit repo
cd /path/to/gameragkit

# Start the GameRagKit server
python -m gameragkit.server --port 5280
```

The server should start on `http://127.0.0.1:5280`

### Step 2: Build the Paper Plugin

From the **gameragkit-java** repository root:

```bash
# Clone the repo if you haven't already
git clone https://github.com/yourusername/gameragkit-java.git
cd gameragkit-java

# Build the Paper plugin with real Paper API
./gradlew :mc-sample-paper:shadowJar -PuseRealPaperApi=true
```

The plugin JAR will be created at:
```
mc-sample-paper/build/libs/mc-sample-paper-all.jar
```

### Step 3: Set Up Paper Server

#### 3.1 Download Paper

```bash
cd server/
wget https://api.papermc.io/v2/projects/paper/versions/1.20.4/builds/497/downloads/paper-1.20.4-497.jar -O paper.jar
```

Or download manually from [PaperMC Downloads](https://papermc.io/downloads/paper)

#### 3.2 Run Paper Once to Generate Files

```bash
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

Accept the EULA:
```bash
echo "eula=true" > eula.txt
```

Run again:
```bash
java -Xmx2G -Xmx1G -jar paper.jar --nogui
```

Stop the server (`stop` command in console).

#### 3.3 Install the Plugin

```bash
# Create plugins directory
mkdir -p plugins/

# Copy the built plugin
cp ../path/to/gameragkit-java/mc-sample-paper/build/libs/mc-sample-paper-all.jar plugins/MCGameRagDemo.jar
```

### Step 4: Configure the Plugin

Start the server once to generate the config:

```bash
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

Stop it (`stop`), then edit the config:

```bash
nano plugins/MCGameRagDemo/config.yml
```

Set the GameRagKit endpoint:

```yaml
gamerag:
  url: "http://127.0.0.1:5280"
  apiKey: ""  # Leave empty if no auth required
```

### Step 5: Start the Server

```bash
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

Look for the plugin loading message:
```
[MCGameRagDemo] Loaded MCGameRagDemo plugin
[MCGameRagDemo] Connected to GameRagKit at http://127.0.0.1:5280
```

### Step 6: Connect with TLauncher

1. **Open TLauncher**
2. **Select Minecraft version 1.20.4** (match your Paper version)
3. **Launch the game**
4. **Multiplayer → Add Server**
   - Server Name: `GameRagKit Demo`
   - Server Address: `localhost:25565`
5. **Join the server**

### Step 7: Test the Plugin

In Minecraft chat, try these commands:

```
/ask What can you make for me?
/ask Is it safe near the East Gate at night?
/ask Tell me about Riverton
```

The NPC should respond in-character with contextual information!

## Plugin Commands

| Command | Description |
|---------|-------------|
| `/ask <question>` | Ask the NPC a question |
| `/npc reload` | Reload the plugin config |
| `/npc status` | Check GameRagKit connection status |

## Configuration

### Plugin Config (`plugins/MCGameRagDemo/config.yml`)

```yaml
gamerag:
  # GameRagKit endpoint URL
  url: "http://127.0.0.1:5280"

  # API key (if required)
  apiKey: ""

  # NPC configuration file
  npcConfig: "blacksmith.yaml"

  # Response timeout (milliseconds)
  timeout: 30000
```

### NPC Config (`plugins/MCGameRagDemo/npc/blacksmith.yaml`)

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

rag:
  sources:
    - file: world/town-riverton.md
    - file: npc/blacksmith/notes.txt
  chunk_size: 450
  overlap: 60
  top_k: 4

providers:
  routing:
    mode: local-only
  local:
    provider: ollama
    chat_model: llama3.2
    embed_model: nomic-embed-text
    endpoint: http://localhost:11434
```

## Creating a TLauncher Modpack

To distribute this demo as a modpack:

### 1. Package the Server

```bash
cd server/
zip -r ../gameragkit-minecraft-server.zip \
  paper.jar \
  plugins/ \
  world/ \
  config/ \
  eula.txt \
  server.properties
```

Exclude:
- `logs/` (generated at runtime)
- `cache/` (generated at runtime)

### 2. Create Client-Side Modpack (Optional)

For QoL improvements, you can add client mods to TLauncher:

1. **OptiFine** - Performance
2. **JourneyMap** - Minimap
3. **JEI** - Recipe viewer

### 3. Create Installation Instructions

Create `README-MODPACK.txt`:

```txt
GameRagKit Minecraft Demo - Installation Instructions

Prerequisites:
- Java 17 or higher
- TLauncher
- Docker
- Ollama (with llama3.2 and nomic-embed-text models)

Setup:
1. Extract gameragkit-minecraft-server.zip
2. Start PostgreSQL (see included docker-compose.yml)
3. Start GameRagKit endpoint (see instructions in GAMERAG-SETUP.txt)
4. Run start-server.sh (Linux/Mac) or start-server.bat (Windows)
5. Open TLauncher, add server "localhost:25565"
6. Join and use /ask <question> to talk to NPCs

For more info, see the full documentation at:
https://github.com/yourusername/gameragkit-demos
```

### 4. Create Start Scripts

`start-server.sh` (Linux/Mac):
```bash
#!/bin/bash
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

`start-server.bat` (Windows):
```batch
@echo off
java -Xmx2G -Xms1G -jar paper.jar --nogui
pause
```

### 5. Test on Clean Machine

Before distributing:
1. Copy the zip to a new directory
2. Follow your own instructions
3. Verify everything works
4. Update instructions based on issues found

## Troubleshooting

### Plugin Not Loading

Check server logs (`logs/latest.log`) for errors:
```bash
tail -f logs/latest.log
```

Common issues:
- Wrong Java version (need 17+)
- Plugin JAR in wrong location (should be in `plugins/`)
- Paper version mismatch

### Can't Connect to GameRagKit

Check:
```bash
# Is GameRagKit running?
curl http://127.0.0.1:5280

# Is the URL correct in config.yml?
cat plugins/MCGameRagDemo/config.yml
```

### No Response from NPC

Check:
1. Is PostgreSQL running? (`docker ps | grep gamerag-postgres`)
2. Are Ollama models downloaded? (`ollama list`)
3. Is Ollama running? (`curl http://localhost:11434`)
4. Check plugin logs for errors

### TLauncher Can't Connect

- Make sure server is running (`Server thread/INFO]: Done!`)
- Check server address is `localhost:25565`
- Verify Minecraft version matches Paper version
- Check firewall isn't blocking port 25565

### Performance Issues

If responses are slow:
- Use a smaller model (`ollama pull llama3.2`)
- Reduce `top_k` in NPC config
- Increase server RAM (`-Xmx4G`)
- Check CPU/RAM usage

## Development Tips

### Rebuilding the Plugin

After code changes:
```bash
./gradlew :mc-sample-paper:shadowJar -PuseRealPaperApi=true
cp mc-sample-paper/build/libs/mc-sample-paper-all.jar /path/to/server/plugins/MCGameRagDemo.jar
```

Reload in-game:
```
/reload confirm
```

Or restart the server.

### Testing Locally

Use the included test script:
```bash
cd mc-sample-paper/
./test-plugin.sh
```

### Adding More NPCs

1. Create a new NPC config in `plugins/MCGameRagDemo/npc/`
2. Add knowledge files
3. Update `config.yml` to reference the new NPC
4. Reload plugin

## Advanced: Using Cloud APIs

To use cloud APIs (OpenAI, Gemini, etc.) instead of Ollama:

1. Update GameRagKit endpoint config
2. Update NPC YAML to use cloud provider:

```yaml
providers:
  routing:
    mode: cloud-only
  cloud:
    provider: openai
    chat_model: gpt-4o-mini
    embed_model: text-embedding-3-small
    endpoint: https://api.openai.com/
```

3. Set API key in environment or config
4. Restart GameRagKit endpoint and server

## Resources

- [GameRagKit Documentation](https://github.com/yourusername/gameragkit)
- [GameRagKit-Java Repository](https://github.com/yourusername/gameragkit-java)
- [Paper API Documentation](https://docs.papermc.io/)
- [Ollama Documentation](https://ollama.ai/docs)
- [TLauncher](https://tlauncher.org/)

## Next Steps

- Add more NPCs with different personalities
- Create custom quests triggered by NPC conversations
- Integrate with other plugins (economy, quests, etc.)
- Build custom client mods for better NPC interaction
- Deploy on a public server for multiplayer testing

## License

MIT License - See repository LICENSE file for details
