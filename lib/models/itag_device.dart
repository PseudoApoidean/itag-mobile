import 'itag_capabilities.dart';

class ItagDevice {
  final String id;
  final String name;
  final int rssi;
  final Object? backendDevice;
  final ItagCapabilities capabilities;

  ItagDevice({
    required this.id,
    required this.name,
    required this.rssi,
    this.backendDevice,
    required this.capabilities,
  });
}
