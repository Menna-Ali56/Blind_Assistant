import 'package:baseer/core/models/bundled/bundled_model_specs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('a device without external storage uses the app folder', () async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'getApplicationDocumentsDirectory'
          ? '/app/documents'
          : throw UnsupportedError(call.method),
    );

    expect((await externalModelRoot()).path, '/app/documents');
  });
}
