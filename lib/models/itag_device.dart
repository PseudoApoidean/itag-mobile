import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class ItagDevice {
  final String id;
  final String name;
  final int rssi;
  final BluetoothDevice device;

  ItagDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.device,
  });

  factory ItagDevice.fromScanResult(ScanResult result) {
    final device = result.device;

    return ItagDevice(
      id: device.remoteId.str,
      name: device.platformName.isNotEmpty
          ? device.platformName
          : device.remoteId.str,
      rssi: result.rssi,
      device: device,
    );
  }
}
