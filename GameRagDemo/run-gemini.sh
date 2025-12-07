#!/bin/bash
set -a  # Auto-export variables
source .env.gemini
set +a

cd "$(dirname "$0")" && \
sudo docker exec gamerag-postgres psql -U rag -d gamerag -c "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;" && \
timeout 30 dotnet run NPCs/blacksmith-gemini.yaml << 'INPUT'
What can you make for me?
Is it safe near the East Gate at night?
exit
INPUT
