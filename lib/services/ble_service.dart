import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/itag_device.dart';

class BleService {
  BleService._internal();
  static final BleService instance = BleService._internal();

  Stream<List<ItagDevice>> get scanResults =>
      FlutterBluePlus.scanResults.map(
        (results) => results
            .map((r) => ItagDevice.fromScanResult(r))
            .toList(),
      );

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
