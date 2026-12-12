#!/usr/bin/env bash
# server-sftp.sh
set -euo pipefail

# === functions ===
usage() {
  echo "Usage: $0"
  echo "Open an SFTP session in the remote deployment directory."
}

# === help ===
if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then
  usage
  exit 0
fi

# === variables ===
source ./.env

# === checks ===
: "${SSH_ADDRESS:?}"
: "${REMOTE_DIR:?}"

# === main ===
local_dir="user/$(date -u +%Y%m%d-%H%M%SZ)"
mkdir -p "$local_dir"
cd "$local_dir"

exec sftp -- "$SSH_ADDRESS:${REMOTE_DIR%/}/"
