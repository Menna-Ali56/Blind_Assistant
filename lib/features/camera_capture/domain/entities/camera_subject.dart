/// What the user wants to photograph, each one has its own aiming hint
enum CameraSubject {
  text(hasPages: true),
  currency(frames: 3),
  scene;

  const CameraSubject({this.frames = 1, this.hasPages = false});

  /// How many photos one tap takes, a note is spoken only when all agree
  final int frames;

  /// True when more pages can follow the first photo
  final bool hasPages;
}
