# Baseer

An Arabic voice first assistant for blind and low vision people. It is a
Flutter app with models that run on the phone and a server for the rest.

## Run

```bash
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

Copy `config/dev.example.json` to `config/dev.json` first. The server address
can also be set inside the app under settings.

On Linux the build needs the GStreamer packages:

```bash
sudo apt install libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev
```

The camera, the microphone models and text recognition work on Android only.
On Linux those screens tell the user that the feature is not available.

## Models

The model files are too large for git. Put them in the Android assets once:

```bash
tool/stage_bundled_models.sh <vad-dir> <asr-dir> <vision-dir> <currency-dir> [arabic-ocr-file]
```

The last file is the Arabic reader and may be left out.

The app checks the sha256 of every large model. The detector and the currency
model are checked before use, the speech models right after they are copied.
The voice for speech has its own script, `tool/stage_piper_model.sh`.

## Features that wait for a service

They are off and say so in the app. Each one has a switch in
`config/dev.example.json`. The switches, the expected requests and the model
updates are described in `docs/waiting_services.md`.

## Guides

- `docs/user_guide_ar.md` and `docs/user_guide_en.md` for the people who use it
- `docs/developer_guide.md` for the people who change it

## Checks

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

## Release build

1. Copy `android/key.properties.example` to `android/key.properties`
2. Fill in the path of the keystore and its passwords. Git ignores this file
3. Build with `flutter build apk --release --target-platform android-arm64`

For Google Play build `flutter build appbundle --release`. The models then go
into the install time asset pack `android/model_pack`, so the base app stays
small. The bundle build copies them from the Android assets by itself.

A release build talks to `https` server addresses only.

Without `key.properties` the release file is not signed and cannot be
installed. Use `flutter run --profile` to try a fast build on a phone.

Store texts and the privacy draft are in `store/`.
