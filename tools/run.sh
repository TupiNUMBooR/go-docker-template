#!/usr/bin/env bash
# run.sh
set -euo pipefail

cleanup() {
  printf '\n=== Stop containers ===\n'
  docker compose down --remove-orphans
}

printf '\n=== Remove old containers ===\n'
docker compose down --remove-orphans

trap cleanup EXIT

printf '\n=== Build and start ===\n'
docker compose up --build
