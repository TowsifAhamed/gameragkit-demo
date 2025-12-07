# Creating a TLauncher Modpack for GameRagKit Minecraft Demo

This guide explains how to package your GameRagKit Minecraft server and plugin as a distributable modpack for TLauncher.

## Important Note About Modpacks

**TLauncher modpacks** can include:
- Client-side mods (Forge/Fabric)
- Server files (for self-hosting)
- Configuration files
- Resource packs

**However**: The GameRagKit plugin is a **server-side Paper plugin**, not a client mod. This means:
- Players must connect to a server running the plugin
- The "modpack" will primarily be a **server package** with optional client QoL mods
- Each player needs to either host the server themselves or connect to a shared server

## Modpack Distribution Options

### Option 1: Self-Hosted Server Pack

Package the server for users to run locally and connect to themselves.

**Best for**: Single-player testing, small friend groups

### Option 2: Shared Server + Client Modpack

Host a central server and distribute a lightweight client modpack with QoL mods.

**Best for**: Larger communities, public demos

This guide covers **Option 1** (self-hosted).

## Prerequisites

Before creating the modpack, ensure your server is fully working:
- [x] Paper server runs successfully
- [x] MCGameRagDemo plugin loads without errors
- [x] GameRagKit endpoint is reachable
- [x] NPCs respond correctly to `/ask` commands
- [x] All configuration files are correct

## Step 1: Prepare Server Files

### 1.1 Clean Up the Server Directory

```bash
cd ~/gameragkit\ demo/GameRagJava-Demo/server

# Remove runtime-generated files
rm -rf logs/
rm -rf cache/
rm -rf .cache/
rm -f usercache.json
rm -f banned-ips.json
rm -f banned-players.json
rm -f ops.json
rm -f whitelist.json

# Optional: Remove world data (for clean start)
# rm -rf world/ world_nether/ world_the_end/
```

### 1.2 Verify Essential Files

Make sure you have:
```
server/
├── paper.jar
├── eula.txt (with eula=true)
├── server.properties
├── plugins/
│   └── MCGameRagDemo.jar
│   └── MCGameRagDemo/
│       ├── config.yml
│       ├── blacksmith.yaml
│       ├── world/
│       │   └── town-riverton.md
│       └── npc/
│           └── blacksmith/
│               └── notes.txt
└── config/ (Paper configs)
```

## Step 2: Create Dependency Setup Scripts

Users will need to start PostgreSQL, Ollama, and GameRagKit. Create helper scripts.

### 2.1 Create Docker Compose File

```bash
cd ~/gameragkit\ demo/GameRagJava-Demo/
nano docker-compose.yml
```

Add:
```yaml
version: '3.8'

services:
  postgres:
    image: pgvector/pgvector:pg16
    container_name: gamerag-postgres
    environment:
      POSTGRES_USER: rag
      POSTGRES_PASSWORD: gamerag123
      POSTGRES_DB: gamerag
    ports:
      - "5432:5432"
    volumes:
      - gamerag-data:/var/lib/postgresql/data
    restart: unless-stopped

volumes:
  gamerag-data:
```

### 2.2 Create Start Scripts

**Linux/Mac: `start-dependencies.sh`**
```bash
#!/bin/bash

echo "=== GameRagKit Minecraft Demo - Starting Dependencies ==="
echo ""

# Start PostgreSQL
echo "[1/3] Starting PostgreSQL..."
docker-compose up -d postgres
sleep 5

# Start Ollama (if not already running)
echo "[2/3] Checking Ollama..."
if ! pgrep -x "ollama" > /dev/null; then
    echo "Starting Ollama..."
    ollama serve &
    sleep 3
fi

# Pull models if not present
echo "Checking Ollama models..."
if ! ollama list | grep -q "llama3.2"; then
    echo "Pulling llama3.2 (this may take a while)..."
    ollama pull llama3.2
fi

if ! ollama list | grep -q "nomic-embed-text"; then
    echo "Pulling nomic-embed-text..."
    ollama pull nomic-embed-text
fi

# Start GameRagKit server
echo "[3/3] Starting GameRagKit server..."
echo "Note: Make sure you've installed GameRagKit (see SETUP-INSTRUCTIONS.txt)"
echo ""
echo "Run this command in a separate terminal:"
echo "  cd gameragkit && source venv/bin/activate && python -m gameragkit.server --port 5280"
echo ""

echo "=== Dependencies ready! ==="
echo "Next: Start the Minecraft server with ./start-server.sh"
```

**Windows: `start-dependencies.bat`**
```batch
@echo off
echo === GameRagKit Minecraft Demo - Starting Dependencies ===
echo.

echo [1/3] Starting PostgreSQL...
docker-compose up -d postgres
timeout /t 5 /nobreak

echo [2/3] Checking Ollama...
tasklist /FI "IMAGENAME eq ollama.exe" 2>NUL | find /I /N "ollama.exe">NUL
if "%ERRORLEVEL%"=="1" (
    echo Starting Ollama...
    start ollama serve
    timeout /t 3 /nobreak
)

echo Checking Ollama models...
ollama list | findstr "llama3.2" >nul
if errorlevel 1 (
    echo Pulling llama3.2...
    ollama pull llama3.2
)

ollama list | findstr "nomic-embed-text" >nul
if errorlevel 1 (
    echo Pulling nomic-embed-text...
    ollama pull nomic-embed-text
)

echo [3/3] GameRagKit server
echo Note: Make sure you've installed GameRagKit (see SETUP-INSTRUCTIONS.txt)
echo.
echo Run this command in a separate terminal:
echo   cd gameragkit ^&^& venv\Scripts\activate ^&^& python -m gameragkit.server --port 5280
echo.

echo === Dependencies ready! ===
echo Next: Start the Minecraft server with start-server.bat
pause
```

### 2.3 Create Server Start Scripts

**Linux/Mac: `start-server.sh`**
```bash
#!/bin/bash

echo "=== Starting GameRagKit Minecraft Server ==="
echo ""
echo "Make sure you've started dependencies first (./start-dependencies.sh)"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

cd server/
java -Xmx2G -Xms1G -jar paper.jar --nogui
```

**Windows: `start-server.bat`**
```batch
@echo off
echo === Starting GameRagKit Minecraft Server ===
echo.
echo Make sure you've started dependencies first (start-dependencies.bat)
echo.
echo Press Ctrl+C to stop the server
echo.

cd server
java -Xmx2G -Xms1G -jar paper.jar --nogui
pause
```

Make scripts executable:
```bash
chmod +x start-dependencies.sh start-server.sh
```

## Step 3: Create Documentation

### 3.1 Create Main README

```bash
nano README-MODPACK.txt
```

```txt
===================================
GameRagKit Minecraft Demo - Modpack
===================================

This modpack demonstrates AI-powered NPCs in Minecraft using GameRagKit.

WHAT'S INCLUDED:
- Minecraft Paper server (1.20.4)
- MCGameRagDemo plugin (GameRagKit integration)
- Sample NPC: Blacksmith Bram
- World knowledge base
- Setup scripts

WHAT YOU NEED:
1. Java 17+ (https://adoptium.net/)
2. Docker (https://docker.com/get-docker)
3. Ollama (https://ollama.ai)
4. TLauncher (https://tlauncher.org)
5. GameRagKit Python package (see SETUP-INSTRUCTIONS.txt)

QUICK START:
1. Read SETUP-INSTRUCTIONS.txt carefully
2. Run start-dependencies.sh (or .bat on Windows)
3. Start GameRagKit server in separate terminal (see SETUP-INSTRUCTIONS.txt)
4. Run start-server.sh (or .bat on Windows)
5. Open TLauncher, add server "localhost:25565"
6. Join and use /ask <question> to talk to NPCs

EXAMPLE COMMANDS:
/ask What can you make for me?
/ask Is it safe near the East Gate at night?
/ask Tell me about Riverton

NEED HELP?
- GitHub: https://github.com/yourusername/gameragkit-demos
- Issues: https://github.com/yourusername/gameragkit/issues

LICENSE: MIT
```

### 3.2 Create Detailed Setup Instructions

```bash
nano SETUP-INSTRUCTIONS.txt
```

```txt
===================================
GameRagKit Minecraft Demo - Setup
===================================

STEP 1: INSTALL PREREQUISITES
------------------------------

1.1 Install Java 17+
   - Download from https://adoptium.net/
   - Verify: java -version

1.2 Install Docker
   - Download from https://docker.com/get-docker
   - Verify: docker --version

1.3 Install Ollama
   - Download from https://ollama.ai
   - Verify: ollama --version

1.4 Install TLauncher
   - Download from https://tlauncher.org

1.5 Install Python 3.8+
   - Download from https://python.org
   - Verify: python3 --version


STEP 2: INSTALL GAMERAGKIT
---------------------------

2.1 Clone GameRagKit repository
   git clone https://github.com/yourusername/gameragkit.git
   cd gameragkit

2.2 Create virtual environment
   python3 -m venv venv
   source venv/bin/activate  # Linux/Mac
   venv\Scripts\activate     # Windows

2.3 Install GameRagKit
   pip install -e .


STEP 3: START DEPENDENCIES
---------------------------

3.1 Run dependency script
   ./start-dependencies.sh  # Linux/Mac
   start-dependencies.bat   # Windows

   This will:
   - Start PostgreSQL in Docker
   - Start Ollama
   - Pull required models (llama3.2, nomic-embed-text)

3.2 Start GameRagKit server (in NEW terminal)
   cd gameragkit
   source venv/bin/activate
   python -m gameragkit.server --port 5280

   Keep this running!


STEP 4: START MINECRAFT SERVER
-------------------------------

4.1 Run server script (in NEW terminal)
   ./start-server.sh  # Linux/Mac
   start-server.bat   # Windows

4.2 Wait for "Done!" message


STEP 5: CONNECT WITH TLAUNCHER
-------------------------------

5.1 Open TLauncher
5.2 Select Minecraft 1.20.4
5.3 Click Play
5.4 Go to Multiplayer → Add Server
   - Name: GameRagKit Demo
   - Address: localhost:25565
5.5 Join server


STEP 6: TEST
-------------

In-game, press T and type:

/ask What can you make for me?

You should see a response from Bram the blacksmith!


TROUBLESHOOTING
---------------

Q: No response from /ask command
A: Check that GameRagKit server is running (step 3.2)
   Test: curl http://127.0.0.1:5280/health

Q: Server won't start
A: Check Java version (need 17+): java -version

Q: Plugin not loading
A: Check server logs in server/logs/latest.log

Q: Slow responses
A: Normal for local models! First response takes 30-60 seconds.
   Subsequent responses are faster.

Q: Out of memory
A: Increase server RAM: edit start-server script
   Change -Xmx2G to -Xmx4G


NEED MORE HELP?
---------------
Visit: https://github.com/yourusername/gameragkit-demos/issues
```

## Step 4: Package the Modpack

### 4.1 Create Package Directory

```bash
cd ~/gameragkit\ demo/
mkdir -p GameRagJava-Demo-Modpack
cd GameRagJava-Demo-Modpack
```

### 4.2 Copy All Files

```bash
# Copy server
cp -r ../GameRagJava-Demo/server ./

# Copy scripts
cp ../GameRagJava-Demo/start-*.sh ./
cp ../GameRagJava-Demo/start-*.bat ./
cp ../GameRagJava-Demo/docker-compose.yml ./

# Copy documentation
cp ../GameRagJava-Demo/README-MODPACK.txt ./
cp ../GameRagJava-Demo/SETUP-INSTRUCTIONS.txt ./

# Copy license
cp ../LICENSE ./
```

### 4.3 Create Archive

```bash
cd ..
zip -r gameragkit-minecraft-modpack-v1.0.zip GameRagJava-Demo-Modpack/
```

Or for tar.gz:
```bash
tar -czf gameragkit-minecraft-modpack-v1.0.tar.gz GameRagJava-Demo-Modpack/
```

## Step 5: Test the Modpack

**Critical**: Test on a clean system before distributing!

### 5.1 Copy to Test Directory

```bash
mkdir -p /tmp/modpack-test
cd /tmp/modpack-test
unzip ~/gameragkit\ demo/gameragkit-minecraft-modpack-v1.0.zip
cd GameRagJava-Demo-Modpack/
```

### 5.2 Follow Your Own Instructions

Follow SETUP-INSTRUCTIONS.txt step-by-step as if you're a new user.

### 5.3 Note Issues

Document any problems you encounter and update instructions accordingly.

## Step 6: Distribute

### Upload Options

1. **GitHub Releases**
   - Create release in gameragkit-demos repo
   - Upload ZIP file
   - Include changelog

2. **Google Drive / Dropbox**
   - Upload ZIP
   - Share public link
   - Include in README

3. **CurseForge** (for wider distribution)
   - Create modpack project
   - Upload files
   - Add dependencies and instructions

### Distribution Checklist

- [ ] README-MODPACK.txt is clear and accurate
- [ ] SETUP-INSTRUCTIONS.txt is step-by-step
- [ ] Scripts work on Linux/Mac
- [ ] Scripts work on Windows
- [ ] Tested on clean machine
- [ ] All required files included
- [ ] Version number is clear
- [ ] License file included
- [ ] Support/help links included

## Optional: Client-Side Mods

Add quality-of-life client mods for better experience:

### Recommended Mods (Fabric 1.20.4)

1. **Fabric API** (required for other mods)
2. **Simple Voice Chat** - for voice communication
3. **JourneyMap** - minimap and waypoints
4. **AppleSkin** - food/hunger info
5. **Xaero's Minimap** - alternative minimap

### How to Include

1. Create `mods/` directory
2. Download mod JARs
3. Include in modpack ZIP
4. Update instructions for installing mods in TLauncher

## Maintenance

### Updating the Modpack

When you make changes:

1. Update version number (v1.0 → v1.1)
2. Create CHANGELOG.txt documenting changes
3. Test thoroughly
4. Re-package and distribute
5. Notify users of update

### Example CHANGELOG.txt

```txt
CHANGELOG - GameRagKit Minecraft Modpack

v1.1 (2024-XX-XX)
- Added new NPC: Merchant Sarah
- Updated to Paper 1.20.6
- Improved response times
- Fixed config.yml bug

v1.0 (2024-XX-XX)
- Initial release
- Blacksmith NPC
- Ollama support
```

## Conclusion

You now have a distributable modpack! Users can:
- Download one ZIP file
- Follow clear instructions
- Run locally and test
- Experience AI-powered NPCs in Minecraft

## Resources

- [TLauncher Modpack Guide](https://tlauncher.org/en/modpacks.html)
- [CurseForge Publishing](https://support.curseforge.com/)
- [Paper Plugin Development](https://docs.papermc.io/)

## License

MIT License - users are free to modify and redistribute
