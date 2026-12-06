import '../../features/camera/domain/entities/captured_image.dart';
import '../errors/result/result.dart';
import 'image_data_uri.dart';

class ImagePayloadEncoder {
  const ImagePayloadEncoder(this._dataUri);

  final ImageDataUri _dataUri;

  Future<Result<String>> encode(CapturedImage image) =>
      _dataUri.encode(image.bytes);
}
