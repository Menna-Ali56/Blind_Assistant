import '../../../core/models/bundled/bundled_model_specs.dart';
import '../../../core/models/bundled/verified_model_file.dart';
import 'detector_settings.dart';

export '../../../core/models/bundled/verified_model_file.dart'
    show BeforeModelRead, FileHasher, sha256OfFile;

/// The bundled object detector with its known hash
class DetectorModelFile extends VerifiedModelFile {
  DetectorModelFile({
    super.folder = externalModelRoot,
    super.hasher,
    super.expectedHash = DetectorSettings.modelSha256,
    super.beforeRead,
    super.updated,
  }) : super(
         subfolder: DetectorSettings.modelsFolder,
         fileName: DetectorSettings.modelFile,
       );
}
