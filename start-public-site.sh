#!/bin/sh
set -eu

cd "$(dirname "$0")"
export COSC304_APP_PORT=8086
export COSC304_SQL_PORT=1436
export COSC304_APP_CONTAINER=cosc304-lab10-app
export COSC304_SQL_CONTAINER=cosc304-lab10-db

docker compose up -d --build
exec ./.local/ngrok http 8086 --url https://roast-preplan-avoid.ngrok-free.dev
