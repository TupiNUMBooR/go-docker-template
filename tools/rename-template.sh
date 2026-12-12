#!/usr/bin/env bash
# rename-template.sh
set -euo pipefail

# === functions ===
usage() {
  echo "Usage: $0 <project-name> [github-owner]"
  echo "Initialize a new project from go-docker-template."
}

error() {
  echo "Error: $*" >&2
  usage >&2
  exit 2
}

# === help ===
if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then
  usage
  exit 0
fi

# === variables ===
old_name="go-docker-template"
old_owner="tupinumboor"

name="${1:-}"
owner="${2:-$old_owner}"

# === checks ===
[[ $# -ge 1 && $# -le 2 ]] || error "Expected project name and optional owner"
[[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || error "Invalid project name"
[[ "$owner" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || error "Invalid GitHub owner"

for file in README.md src/go.mod compose.yml deploy/compose.yml; do
  [[ -f "$file" ]] || error "Missing file: $file"
done

grep -qx "module $old_name" src/go.mod || error "Template already renamed"

# === main ===
printf '\n=== Rename Go module ===\n'
sed -i "s|^module $old_name\$|module $name|" src/go.mod

printf '\n=== Rename local Compose service ===\n'
sed -i \
  -e "s|^  go-template:|  $name:|" \
  -e "s|image: $old_name:|image: $name:|" \
  compose.yml

printf '\n=== Rename deployment Compose service ===\n'
sed -i \
  -e "s|^  go-template:|  $name:|" \
  -e "s|ghcr.io/$old_owner/$old_name:|ghcr.io/$owner/$name:|" \
  deploy/compose.yml

printf '\n=== Update README ===\n'
sed -i \
  -e "s|$old_owner/$old_name|$owner/$name|g" \
  -e "s|^# $old_name\$|# $name|" \
  -e "s|REMOTE_DIR=/opt/$old_name\$|REMOTE_DIR=/opt/$name|" \
  README.md

printf '\n=== Project initialized ===\n'
echo "Project: $name"
echo "Repository: https://github.com/$owner/$name"
echo "Image: ghcr.io/$owner/$name"
