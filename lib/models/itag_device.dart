class ItagDevice {
  final String id;
  final String name;
  final int rssi;
  final Object? backendDevice;

  ItagDevice({
    required this.id,
    required this.name,
    required this.rssi,
    this.backendDevice,
  });
}
