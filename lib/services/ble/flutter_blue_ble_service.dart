import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../data/gatt/itag_gatt.dart';
import '../../data/gatt/sig_gatt.dart';

import '../../models/connection_state.dart';
import '../../models/itag_capabilities.dart';
import '../../models/itag_device.dart';
import 'ble_service.dart';

class FlutterBlueBleService implements BleService {
  FlutterBlueBleService._();
  static final FlutterBlueBleService instance = FlutterBlueBleService._();

  ItagDevice _fromScanResult(ScanResult result) {
    final device = result.device;

    return ItagDevice(
      id: device.remoteId.str,
      name: device.platformName.isNotEmpty
          ? device.platformName
          : device.remoteId.str,
      rssi: result.rssi,
      backendDevice: device,
      capabilities: ItagCapabilities(
        canBeep: true,
      ),
    );
  }

  @override
  Stream<List<ItagDevice>> get scanResults =>
      FlutterBluePlus.scanResults.map(
        (results) => results.map(_fromScanResult).toList(),
      );

  @override
  Future<void> startScan({Duration timeout = const Duration(seconds: 5)}) {
    return FlutterBluePlus.startScan(timeout: timeout);
  }

  @override
  Future<void> stopScan() => FlutterBluePlus.stopScan();

  @override
  Future<void> connect(ItagDevice device) {
    final backend = device.backendDevice as BluetoothDevice;
    return backend.connect(autoConnect: false);
  }

  @override
  Future<void> disconnect(ItagDevice device) {
    final backend = device.backendDevice as BluetoothDevice;
    return backend.disconnect();
  }

  @override
  Stream<ItagConnectionState> connectionStateFor(ItagDevice device) {
    final backend = device.backendDevice as BluetoothDevice;

    return backend.connectionState.map((state) {
      final isConnected = state.toString().contains('connected');
      return isConnected
          ? ItagConnectionState.connected
          : ItagConnectionState.disconnected;
    });
  }

  @override
  Future<void> beep(ItagDevice device) async {
    final backend = device.backendDevice as BluetoothDevice;

    try {
      await backend.connect(autoConnect: false);
    } catch (_) {}

    final services = await backend.discoverServices();

    BluetoothCharacteristic? alertChar;

    for (final service in services) {
      if (service.uuid == ItagGatt.serviceAlert) {
        for (final c in service.characteristics) {
          if (c.uuid == ItagGatt.charAlert) {
            alertChar = c;
            break;
          }
        }
      }
    }

    if (alertChar == null) {
      throw Exception("iTag alert characteristic (FFE1) not found");
    }

    try {
      await alertChar.write(ItagGatt.cmdAlertOn, withoutResponse: true);
    } catch (_) {
      await alertChar.write(ItagGatt.cmdAlertOnAlt, withoutResponse: true);
    }
  }


  @override
  ItagDevice? createDebugDevice() => null;
}
