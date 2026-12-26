#!/usr/bin/env bash
set -e

echo ">>> Bringing up Docker compose (db + API)"
docker compose up -d

echo ">>> Waiting for DB to be ready"
sleep 3

echo ">>> Checking API health"
curl -s http://localhost:3000/jobs > /dev/null && echo "API is up!" || echo "API not reachable yet"

echo ">>> Dashboard is at http://localhost:3000 (or open knitzone-dashboard.html)"
