# GameRagKit-Java Minecraft Demo - Complete Setup Guide

This is a **step-by-step guide** to set up the GameRagKit Minecraft Paper plugin demo from scratch.

## Overview

You'll be setting up:
1. PostgreSQL database (for vector storage)
2. Ollama (for local AI models)
3. GameRagKit server (the RAG endpoint)
4. Minecraft Paper server (with the plugin)
5. TLauncher (to connect and test)

**Estimated time**: 30-45 minutes

## Step 1: Install Prerequisites

### 1.1 Verify Java 17+

```bash
java -version
```

Should output Java 17 or higher. If not, install:

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install openjdk-17-jdk
```

**macOS:**
```bash
brew install openjdk@17
```

**Windows:**
Download from [Adoptium](https://adoptium.net/)

### 1.2 Install Docker

```bash
docker --version
```

If not installed, follow [Docker installation guide](https://docs.docker.com/get-docker/)

### 1.3 Verify Ollama

```bash
ollama --version
```

Already installed on this laptop! If not on your machine, install from [ollama.ai](https://ollama.ai)

### 1.4 Verify TLauncher

TLauncher is already installed on this laptop. If not on your machine, download from [tlauncher.org](https://tlauncher.org/)

## Step 2: Set Up the Database

### 2.1 Start PostgreSQL with pgvector

```bash
docker run -d \
  --name gamerag-postgres \
  -e POSTGRES_USER=rag \
  -e POSTGRES_PASSWORD=gamerag123 \
  -e POSTGRES_DB=gamerag \
  -p 5432:5432 \
  --restart unless-stopped \
  pgvector/pgvector:pg16
```

### 2.2 Verify it's Running

```bash
docker ps | grep gamerag-postgres
```

You should see the container running.

### 2.3 Test Connection

```bash
docker exec -it gamerag-postgres psql -U rag -d gamerag -c "SELECT version();"
```

Should output PostgreSQL version.

## Step 3: Set Up Ollama Models

### 3.1 Start Ollama Service

```bash
ollama serve
```

Or if it's already running as a service, just verify:
```bash
curl http://localhost:11434
```

### 3.2 Pull Required Models

**For chat (choose one based on your RAM):**

```bash
# Recommended for 8GB RAM
ollama pull llama3.2

# Or for 16GB+ RAM (better quality)
ollama pull llama3.1:8b
```

**For embeddings (required):**

```bash
ollama pull nomic-embed-text
```

### 3.3 Verify Models

```bash
ollama list
```

Should show both models installed.

## Step 4: Clone and Set Up GameRagKit

### 4.1 Clone the Repository

```bash
cd ~
git clone https://github.com/yourusername/gameragkit.git
cd gameragkit
```

### 4.2 Install Python Dependencies

```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install gameragkit
pip install -e .
```

### 4.3 Start GameRagKit Server

```bash
python -m gameragkit.server --port 5280 --host 127.0.0.1
```

Keep this running in a terminal. You should see:
```
GameRagKit server running on http://127.0.0.1:5280
```

### 4.4 Test the Endpoint

In a **new terminal**:
```bash
curl http://127.0.0.1:5280/health
```

Should return `{"status": "ok"}` or similar.

## Step 5: Clone and Build GameRagKit-Java

### 5.1 Clone the Repository

```bash
cd ~
git clone https://github.com/yourusername/gameragkit-java.git
cd gameragkit-java
```

### 5.2 Build the Paper Plugin

```bash
./gradlew :mc-sample-paper:shadowJar -PuseRealPaperApi=true
```

This will take a few minutes the first time (downloading dependencies).

### 5.3 Verify the Build

```bash
ls -lh mc-sample-paper/build/libs/
```

You should see `mc-sample-paper-all.jar` (around 5-10 MB).

## Step 6: Set Up Minecraft Paper Server

### 6.1 Create Server Directory

```bash
cd ~/gameragkit demo/GameRagJava-Demo/
mkdir -p server
cd server
```

### 6.2 Download Paper

**Option A: Using wget**
```bash
wget https://api.papermc.io/v2/projects/paper/versions/1.20.4/builds/497/downloads/paper-1.20.4-497.jar -O paper.jar
```

**Option B: Manual Download**
Visit [papermc.io/downloads](https://papermc.io/downloads/paper) and download Paper 1.20.4

### 6.3 First Run (Generate Files)

```bash
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

It will complain about EULA. Accept it:

```bash
echo "eula=true" > eula.txt
```

Run again:
```bash
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

Wait for it to finish starting (look for `Done!`). Then stop it:
```
stop
```

### 6.4 Install the Plugin

```bash
mkdir -p plugins/
cp ~/gameragkit-java/mc-sample-paper/build/libs/mc-sample-paper-all.jar plugins/MCGameRagDemo.jar
```

### 6.5 Configure the Plugin

Start the server once more:
```bash
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

Stop it (`stop`), then edit the config:

```bash
nano plugins/MCGameRagDemo/config.yml
```

Update:
```yaml
gamerag:
  url: "http://127.0.0.1:5280"
  apiKey: ""
```

Save and exit (Ctrl+O, Enter, Ctrl+X).

### 6.6 Add Knowledge Files

```bash
mkdir -p plugins/MCGameRagDemo/world
mkdir -p plugins/MCGameRagDemo/npc/blacksmith

# Copy from shared demo resources
cp ~/gameragkit\ demo/GameRagDemo/shared/world/town-riverton.md \
   plugins/MCGameRagDemo/world/

cp ~/gameragkit\ demo/GameRagDemo/shared/npc/blacksmith/notes.txt \
   plugins/MCGameRagDemo/npc/blacksmith/
```

### 6.7 Add NPC Config

```bash
cp ~/gameragkit\ demo/GameRagDemo/shared/NPCs/blacksmith-ollama.yaml \
   plugins/MCGameRagDemo/blacksmith.yaml
```

## Step 7: Start Everything

You need **4 terminals running**:

**Terminal 1: PostgreSQL**
```bash
# Already running in Docker
docker logs -f gamerag-postgres
```

**Terminal 2: Ollama**
```bash
# Should be running as service, or:
ollama serve
```

**Terminal 3: GameRagKit Server**
```bash
cd ~/gameragkit
source venv/bin/activate
python -m gameragkit.server --port 5280
```

**Terminal 4: Minecraft Server**
```bash
cd ~/gameragkit\ demo/GameRagJava-Demo/server
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

Wait for `Done!` message in the Minecraft server terminal.

## Step 8: Connect with TLauncher

### 8.1 Launch TLauncher

Open TLauncher application.

### 8.2 Select Version

- Choose **Minecraft 1.20.4** (match your Paper version)
- Click **Play**

### 8.3 Add Server

In Minecraft:
1. Click **Multiplayer**
2. Click **Add Server**
3. Server Name: `GameRagKit Demo`
4. Server Address: `localhost:25565`
5. Click **Done**

### 8.4 Join Server

Double-click the server to join.

## Step 9: Test the Plugin

Once in-game, press `T` to open chat and try:

```
/ask What can you make for me?
```

You should see a response from the blacksmith NPC!

Try more questions:
```
/ask Is it safe near the East Gate at night?
/ask Tell me about Riverton
/ask How can I prepare for the goblin raids?
```

## Troubleshooting

### No Response from /ask Command

**Check GameRagKit server logs** (Terminal 3). Look for errors.

**Check Minecraft server logs** (Terminal 4). Look for:
```
[MCGameRagDemo] Sent request to GameRagKit
```

**Test GameRagKit endpoint:**
```bash
curl -X POST http://127.0.0.1:5280/ask \
  -H "Content-Type: application/json" \
  -d '{"question": "test", "npc_id": "blacksmith-riverton"}'
```

### Plugin Not Loading

**Check Paper version matches:**
```bash
java -jar paper.jar --version
```

**Check plugin file is in right place:**
```bash
ls -l plugins/MCGameRagDemo.jar
```

**Check server logs for errors:**
```bash
grep -i error logs/latest.log
```

### Slow Responses

This is normal for local models! First response takes 30-60 seconds as the model loads.

**To speed up:**
- Use smaller model (`llama3.2` instead of `llama3.1:70b`)
- Reduce `top_k` in NPC config (from 4 to 2)
- Ensure Ollama is using GPU if available

### Can't Connect to Server

**Check server is running:**
```bash
netstat -an | grep 25565
```

**Check firewall:**
```bash
sudo ufw allow 25565
```

**Check server.properties:**
```bash
grep online-mode server.properties
```

Should be `online-mode=false` for TLauncher.

## Success!

If everything works, you now have:
- ✅ AI-powered NPCs in Minecraft
- ✅ Local models (privacy + no costs)
- ✅ RAG-based contextual responses
- ✅ TLauncher integration

## Next Steps

- Add more NPCs with different personalities
- Expand the knowledge base (add more .md files)
- Try cloud models (OpenAI, Gemini) for better quality
- Create quests based on NPC conversations
- Package as a modpack for friends

## Need Help?

- [GameRagKit Issues](https://github.com/yourusername/gameragkit/issues)
- [GameRagKit-Java Issues](https://github.com/yourusername/gameragkit-java/issues)
- [Paper Discord](https://discord.gg/papermc)
