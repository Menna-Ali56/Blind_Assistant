#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <path-to-extracted-vits-piper-ar_JO-kareem-medium>" >&2
  exit 1
fi

SOURCE_DIR="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_DIR="$REPO_ROOT/android/app/src/main/assets/piper"

MODEL_FILE="ar_JO-kareem-medium.onnx"
TOKENS_FILE="tokens.txt"
DATA_DIR="espeak-ng-data"
VERSION_FILE="version.txt"

for required in "$MODEL_FILE" "$TOKENS_FILE" "$DATA_DIR"; do
  if [ ! -e "$SOURCE_DIR/$required" ]; then
    echo "Missing required item: $SOURCE_DIR/$required" >&2
    exit 1
  fi
done

mkdir -p "$TARGET_DIR"
find "$TARGET_DIR" -mindepth 1 ! -name '.gitkeep' -exec rm -rf {} +

cp "$SOURCE_DIR/$MODEL_FILE" "$TARGET_DIR/$MODEL_FILE"
cp "$SOURCE_DIR/$TOKENS_FILE" "$TARGET_DIR/$TOKENS_FILE"
cp -R "$SOURCE_DIR/$DATA_DIR" "$TARGET_DIR/$DATA_DIR"
sha256sum "$TARGET_DIR/$MODEL_FILE" | awk '{print $1}' > "$TARGET_DIR/$VERSION_FILE"

echo "Staged Piper model into $TARGET_DIR (version: $(cat "$TARGET_DIR/$VERSION_FILE"))"
