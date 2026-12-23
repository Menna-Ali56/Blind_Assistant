/// Location sharing is not asked because no feature reads the phone position
/// Outdoor navigation in Phase 7 must add its own scope here
enum ConsentScope {
  imageUpload,
  audioUpload;

  String get key => name;

  /// Audio is asked only while open voice questions can send it
  static Set<ConsentScope> asked({required bool openVoice}) => {
    imageUpload,
    if (openVoice) audioUpload,
  };
}
