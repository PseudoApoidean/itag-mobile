import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  BleService._internal();
  static final BleService instance = BleService._internal();

  // Public scan results stream
  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.scanResults;

  // Public scanning state stream
  Stream<bool> get isScanning => FlutterBluePlus.isScanning;

  Future<void> startScan({Duration timeout = const Duration(seconds: 5)}) async {
    await FlutterBluePlus.startScan(timeout: timeout);
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  Future<void> connect(BluetoothDevice device) async {
    await device.connect(autoConnect: false);
  }

  Future<void> disconnect(BluetoothDevice device) async {
    await device.disconnect();
  }
}
