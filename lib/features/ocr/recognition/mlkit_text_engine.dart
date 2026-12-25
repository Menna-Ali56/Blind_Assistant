import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'text_engine.dart';

/// Reads text on the device with Google ML Kit
class MlKitTextEngine implements TextEngine {
  MlKitTextEngine({this._script = TextRecognitionScript.latin});

  final TextRecognitionScript _script;
  TextRecognizer? _recognizer;

  @override
  Future<RawText> read(String imagePath) async {
    final recognizer = _recognizer ??= TextRecognizer(script: _script);
    final result = await recognizer.processImage(
      InputImage.fromFilePath(imagePath),
    );
    return RawText([
      for (final block in result.blocks)
        RawTextBlock(
          text: block.text,
          languages: block.recognizedLanguages,
          left: block.boundingBox.left,
          top: block.boundingBox.top,
          width: block.boundingBox.width,
          height: block.boundingBox.height,
        ),
    ], latinOnly: true);
  }

  @override
  Future<void> close() async {
    final recognizer = _recognizer;
    _recognizer = null;
    await recognizer?.close();
  }
}
