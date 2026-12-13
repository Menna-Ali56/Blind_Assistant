/// Mobility features ask this before they start
/// It stays closed until the user accepts the white cane disclaimer
abstract interface class MobilityGate {
  bool get isOpen;

  Future<bool> check();
}
