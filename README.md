# Baseer

An Arabic voice first assistant for blind and low vision people. It is a
Flutter app with models that run on the phone and a server for the rest.

## Run

1. Install Flutter 3.47.7 and run `flutter pub get`.
2. Get the models and stage them, see below.
3. Copy `config/dev.example.json` to `config/dev.json` and set the address of
   the server. It can also be set inside the app under settings.
4. Connect an Android phone and run:

```bash
flutter run --profile --dart-define-from-file=config/dev.json
```

The camera, the speech models and text recognition work on Android only. On
Linux those screens say that the feature is not available. The Linux build
needs `libgstreamer1.0-dev` and `libgstreamer-plugins-base1.0-dev`.

## Models

The model files are too large for git. Git ignores the folders they go to.

| File | Used for | Where it comes from |
|---|---|---|
| `silero_vad.onnx` | Finding speech | [onnx-community/silero-vad](https://huggingface.co/onnx-community/silero-vad) |
| `omnilingual_asr_int8.onnx` and `omnilingual_tokens.txt` | Understanding speech | [sherpa-onnx, asr-models release](https://github.com/k2-fsa/sherpa-onnx/releases/tag/asr-models), the archive `sherpa-onnx-omnilingual-asr-1600-languages-300M-ctc-int8-2025-11-12` |
| `ar_JO-kareem-medium.onnx`, `tokens.txt`, `espeak-ng-data` | The Arabic voice | [sherpa-onnx, tts-models release](https://github.com/k2-fsa/sherpa-onnx/releases/tag/tts-models), the archive `vits-piper-ar_JO-kareem-medium` |
| `dfine_small_int8.onnx` | Naming objects | AI team, made from [dfine-small-coco](https://huggingface.co/ustc-community/dfine-small-coco) |
| `efficientdet_lite0_int8.tflite` | Obstacle warnings | [MediaPipe object detector](https://ai.google.dev/edge/mediapipe/solutions/vision/object_detector), EfficientDet Lite0 int8 |
| `mobilenetv3_large_egp_fp16.onnx` | Egyptian notes | AI team |
| `arabic_PP-OCRv5_mobile_rec_fp16.onnx` | Reading a line of Arabic | AI team, optional |
| `PP-OCRv5_mobile_det.onnx` | Finding lines on a page | AI team, optional |

Put them in the Android assets once:

```bash
tool/stage_piper_model.sh <folder of the voice>
tool/stage_bundled_models.sh <vad-dir> <asr-dir> <vision-dir> <currency-dir> [arabic-reader-file] [line-finder-file]
```

The app checks the sha256 of every large model. The scripts print the build
value for a file that is new.

## Features that wait for a service or a model

Each one is finished in the app and is turned on by a build value or a file,
without a code change. A feature that is off says so in the app.

| Feature | What turns it on | Waits for |
|---|---|---|
| Describe a place, read a page, check a note on the server | `API_BASE_URL` | AI and backend |
| Places inside a building | `API_BASE_URL` | Backend |
| Question about a photo | `PHOTO_QUESTIONS` | Backend and AI, request not agreed |
| Walking directions | `WALKING_ROUTES` | Backend, requests not agreed |
| Open voice questions | `OPEN_VOICE_QUESTIONS` | Backend and AI |
| Arabic reading on the phone | The file and `ARABIC_OCR_SHA256` | AI |
| Finding lines on a page | The file and `ARABIC_OCR_DET_SHA256` | AI |
| A new note model | The file and `CURRENCY_SHA256` | AI |
| A new object model | The file and `DETECTOR_SHA256` | AI |
| A new obstacle model | The file and `OBSTACLE_SHA256` | AI |
| Model updates over the network | `MODEL_MANIFEST_URL` and `MODEL_PUBLIC_KEY` | AI and backend, list not agreed |

A new model must keep the inputs and outputs of the old one. The note model may
give one more output after the six notes for a photo with no known note. This
place for it is a proposal.

The Arabic reader takes `1 x 3 x 48 x width` and gives one score for each
character of `assets/ocr/arabic_characters.txt`, with the blank first and the
space last. The line finder takes `1 x 3 x height x width`, where both sides
divide by 32 and the longer one is at most 960, blue first, and gives one score
from 0 to 1 for each point. It does nothing without the reader.

### Requests that are not agreed yet

Every path starts with `/api/v1`. Answers use the envelope and the error codes
in `contracts/`.

| Request | Body | Data in the answer |
|---|---|---|
| `POST /vision/ask` | `imageBase64`, `question`, `language` | `answer`, `confidence` from 0 to 1 |
| `POST /navigation/walk/places` | `query` | A list of `name`, `latitude`, `longitude` |
| `POST /navigation/walk/route` | `from` and `to` with `latitude` and `longitude`, `language` | `steps`, each with `instruction`, `distanceMeters`, `latitude`, `longitude`, `source`, `verified` |

`language` is `ar` or `en`. The position of a user must not be saved or logged
on the server.

### The list of models

`MODEL_MANIFEST_URL` is an `https` address of a JSON file with a list named
`models`. Each item has `id`, `version`, `url`, `sha256`, `size` in bytes and
`signature`. The names are `currency`, `objects`, `obstacles`, `arabic_reader`
and `arabic_lines`.

The signature is `SHA256withECDSA` in base64 over `id`, `version`, `url`,
`sha256` and `size`, one on each line. `MODEL_PUBLIC_KEY` is the X509 public key
in base64. The private key never goes into the app or into git.

A file is downloaded on Wi-Fi only and used from the next start of the app. To
go back, list the older file again. A file with a wrong signature, size or hash
is not used.

## Checks

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

The last check turns on every waiting feature against a server that runs only
inside the tests:

```bash
flutter test --dart-define-from-file=test/fake_backend/all_on.json test/fake_backend
```

The tests also check that words for the user live in the `texts` files in both
languages, that a file has at most 150 lines and that no made up answer lives in
the app.

## Release build

1. Copy `android/key.properties.example` to `android/key.properties`.
2. Fill in the path of the keystore and its passwords. Git ignores this file.
3. Build with `flutter build apk --release --target-platform android-arm64`.

For Google Play build `flutter build appbundle --release`. The models then go
into the install time asset pack `android/model_pack`. A release build talks to
`https` addresses only. Without `key.properties` the file is not signed and
cannot be installed.

## Guides for users

`docs/user_guide_ar.md` and `docs/user_guide_en.md`
