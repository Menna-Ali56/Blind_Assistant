#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 4 ] || [ "$#" -gt 6 ]; then
  echo "Usage: $0 <vad-dir> <asr-dir> <vision-dir> <currency-dir> [arabic-ocr-file] [line-detection-file]" >&2
  exit 1
fi

VAD_DIR="$1"
ASR_DIR="$2"
VISION_DIR="$3"
CURRENCY_DIR="$4"
OCR_SOURCE="${5:-}"
LINES_SOURCE="${6:-}"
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
OCR_TARGET="$REPO_ROOT/android/app/src/main/assets/ocr_models"
OCR_FILE="arabic_PP-OCRv5_mobile_rec_fp16.onnx"
LINES_FILE="PP-OCRv5_mobile_det.onnx"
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

if [ -n "$OCR_SOURCE" ] && [ ! -f "$OCR_SOURCE" ]; then
  echo "Missing required file: $OCR_SOURCE" >&2
  exit 1
fi

if [ -n "$LINES_SOURCE" ] && [ ! -f "$LINES_SOURCE" ]; then
  echo "Missing required file: $LINES_SOURCE" >&2
  exit 1
fi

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

# These values are needed only when a file is not the one named in the code
echo "Build values for new files:"
echo "  DETECTOR_SHA256=$(sha256sum "$VISION_TARGET/$DETECTOR_FILE" | awk '{print $1}')"
echo "  OBSTACLE_SHA256=$(sha256sum "$VISION_TARGET/$OBSTACLE_FILE" | awk '{print $1}')"
echo "  CURRENCY_SHA256=$(cat "$CURRENCY_TARGET/$VERSION_FILE")"

# The Arabic reader is optional, the build needs its hash to turn it on
if [ -n "$OCR_SOURCE" ]; then
  mkdir -p "$OCR_TARGET"
  cp "$OCR_SOURCE" "$OCR_TARGET/$OCR_FILE"
  sha256sum "$OCR_TARGET/$OCR_FILE" | awk '{print $1}' > "$OCR_TARGET/$VERSION_FILE"
  echo "Staged ocr_models, build with --dart-define=ARABIC_OCR_SHA256=$(cat "$OCR_TARGET/$VERSION_FILE")"
  rm -f "$OCR_TARGET/$LINES_FILE"
  if [ -n "$LINES_SOURCE" ]; then
    cp "$LINES_SOURCE" "$OCR_TARGET/$LINES_FILE"
    LINES_HASH="$(sha256sum "$OCR_TARGET/$LINES_FILE" | awk '{print $1}')"
    # the marker changes too so a phone that has the reader copies both again
    echo "$(cat "$OCR_TARGET/$VERSION_FILE")-$LINES_HASH" > "$OCR_TARGET/$VERSION_FILE"
    echo "and with --dart-define=ARABIC_OCR_DET_SHA256=$LINES_HASH"
  fi
fi
