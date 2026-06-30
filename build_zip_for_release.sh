#!/bin/bash
set -e

repo_root="$(cd "$(dirname "$0")" && pwd)"
repo_name="$(basename "$repo_root")"
archive="$(dirname "$repo_root")/${repo_name// /_}.zip"

if [ ! -f "$repo_root/M8/_m8c/Makefile" ]; then
  echo 'M8/_m8c is not initialized. Run: git submodule update --init'
  exit 1
fi

rm -f "$archive"
cd "$(dirname "$repo_root")"
zip -r "$archive" "$repo_name" \
  -x '*/.git/*' '*/.git' '*/.build/*' '*/.local/*' '*/src/*.o' '*/src/backends/*.o' '*/m8c'
echo "Created $archive"
