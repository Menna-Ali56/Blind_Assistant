import '../errors/exceptions/model_exception.dart';

const String modelFileEnd = '.onnx';

class ModelManifest {
  const ModelManifest({
    required this.id,
    required this.version,
    required this.url,
    required this.sha256,
    required this.sizeBytes,
    this.signature,
  });

  factory ModelManifest.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final version = json['version'];
    final url = Uri.tryParse('${json['url']}');
    final hash = json['sha256'];
    final size = json['size'];
    // id and version become file names, so no path characters
    final safe = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$');
    if (id is! String ||
        !safe.hasMatch(id) ||
        version is! String ||
        !safe.hasMatch(version) ||
        url == null ||
        url.scheme != 'https' ||
        hash is! String ||
        !RegExp(r'^[A-Fa-f0-9]{64}$').hasMatch(hash) ||
        size is! int ||
        size <= 0 ||
        json['signature'] is! String?) {
      throw const ModelException(message: 'Invalid model manifest');
    }
    return ModelManifest(
      id: id,
      version: version,
      url: url,
      sha256: hash.toLowerCase(),
      sizeBytes: size,
      signature: json['signature'] as String?,
    );
  }

  final String id;
  final String version;
  final Uri url;
  final String sha256;
  final int sizeBytes;

  /// Base64, made over [signedText] with the private key of the models
  final String? signature;

  String get signedText => [id, version, url, sha256, sizeBytes].join('\n');
}
