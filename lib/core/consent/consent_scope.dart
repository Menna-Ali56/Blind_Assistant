/// Location sharing is not asked because no feature reads the phone position
/// Outdoor navigation in Phase 7 must add its own scope here
enum ConsentScope {
  imageUpload,
  audioUpload;

  String get key => name;
}
