#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 4 ]; then
  echo "Usage: $0 <vad-dir> <asr-dir> <vision-dir> <currency-dir>" >&2
  exit 1
fi

VAD_DIR="$1"
ASR_DIR="$2"
VISION_DIR="$3"
CURRENCY_DIR="$4"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
VOICE_TARGET="$REPO_ROOT/android/app/src/main/assets/voice_models"
VISION_TARGET="$REPO_ROOT/android/app/src/main/assets/vision_models"
CURRENCY_TARGET="$REPO_ROOT/android/app/src/main/assets/currency_models"

VAD_FILE="silero_vad.onnx"
ASR_TARGET_MODEL="omnilingual_asr_int8.onnx"
ASR_TARGET_TOKENS="omnilingual_tokens.txt"
DETECTOR_FILE="dfine_small_int8.onnx"
OBSTACLE_FILE="efficientdet_lite0_int8.tflite"
CURRENCY_FILE="mobilenetv3_large_egp_fp16.onnx"
VERSION_FILE="version.txt"

ASR_SRC_MODEL="$ASR_DIR/$ASR_TARGET_MODEL"
[ -f "$ASR_SRC_MODEL" ] || ASR_SRC_MODEL="$ASR_DIR/model.int8.onnx"
ASR_SRC_TOKENS="$ASR_DIR/$ASR_TARGET_TOKENS"
[ -f "$ASR_SRC_TOKENS" ] || ASR_SRC_TOKENS="$ASR_DIR/tokens.txt"

for required in "$VAD_DIR/$VAD_FILE" "$ASR_SRC_MODEL" "$ASR_SRC_TOKENS" "$VISION_DIR/$DETECTOR_FILE" "$VISION_DIR/$OBSTACLE_FILE" "$CURRENCY_DIR/$CURRENCY_FILE"; do
  if [ ! -f "$required" ]; then
    echo "Missing required file: $required" >&2
    exit 1
  fi
done

mkdir -p "$VOICE_TARGET" "$VISION_TARGET" "$CURRENCY_TARGET"
find "$VOICE_TARGET" -mindepth 1 ! -name '.gitkeep' -exec rm -rf {} +
find "$VISION_TARGET" -mindepth 1 ! -name '.gitkeep' -exec rm -rf {} +
find "$CURRENCY_TARGET" -mindepth 1 ! -name '.gitkeep' -exec rm -rf {} +

cp "$VAD_DIR/$VAD_FILE" "$VOICE_TARGET/$VAD_FILE"
cp "$ASR_SRC_MODEL" "$VOICE_TARGET/$ASR_TARGET_MODEL"
cp "$ASR_SRC_TOKENS" "$VOICE_TARGET/$ASR_TARGET_TOKENS"
sha256sum "$VOICE_TARGET/$ASR_TARGET_MODEL" | awk '{print $1}' > "$VOICE_TARGET/$VERSION_FILE"

cp "$VISION_DIR/$DETECTOR_FILE" "$VISION_TARGET/$DETECTOR_FILE"
cp "$VISION_DIR/$OBSTACLE_FILE" "$VISION_TARGET/$OBSTACLE_FILE"
sha256sum "$VISION_TARGET/$DETECTOR_FILE" "$VISION_TARGET/$OBSTACLE_FILE" | awk '{print $1}' | paste -sd- > "$VISION_TARGET/$VERSION_FILE"

cp "$CURRENCY_DIR/$CURRENCY_FILE" "$CURRENCY_TARGET/$CURRENCY_FILE"
sha256sum "$CURRENCY_TARGET/$CURRENCY_FILE" | awk '{print $1}' > "$CURRENCY_TARGET/$VERSION_FILE"

echo "Staged voice_models (version: $(cat "$VOICE_TARGET/$VERSION_FILE"))"
echo "Staged vision_models (version: $(cat "$VISION_TARGET/$VERSION_FILE"))"
echo "Staged currency_models (version: $(cat "$CURRENCY_TARGET/$VERSION_FILE"))"
