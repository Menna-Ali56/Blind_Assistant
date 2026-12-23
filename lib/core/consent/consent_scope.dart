enum ConsentScope {
  imageUpload,
  audioUpload,
  walkLocation;

  String get key => name;

  /// Audio and location are asked only while a feature can send them
  static Set<ConsentScope> asked({
    required bool openVoice,
    bool walking = false,
  }) => {imageUpload, if (openVoice) audioUpload, if (walking) walkLocation};
}
