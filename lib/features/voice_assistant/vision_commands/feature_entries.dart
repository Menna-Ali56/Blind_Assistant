/// Each camera feature adds its screen path here when its module registers
class FeatureEntries {
  final Map<String, String> _paths = {};

  void add(String commandId, String path) => _paths[commandId] = path;

  String? pathFor(String commandId) => _paths[commandId];
}
