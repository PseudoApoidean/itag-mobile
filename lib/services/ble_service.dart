import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/itag_device.dart';
import '../models/connection_state.dart';

class BleService {
  BleService._();
  static final BleService instance = BleService._();

  // Whatever type `connectionState` emits, map it here.
  Stream<ItagConnectionState> connectionStateFor(ItagDevice device) {
    return device.device.connectionState.map((state) {
      // Adjust this comparison to match your actual enum type:
      // e.g. BluetoothConnectionState.connected, BluetoothDeviceState.connected, etc.
      final isConnected = state.toString().contains('connected');

      return isConnected
          ? ItagConnectionState.connected
          : ItagConnectionState.disconnected;
    });
  }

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
