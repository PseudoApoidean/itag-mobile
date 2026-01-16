import 'dart:async';
import 'dart:developer' as developer;

import '../../models/connection_state.dart';
import '../../models/itag_capabilities.dart';
import '../../models/itag_device.dart';
import 'ble_service.dart';

class DebugBleService implements BleService {
  DebugBleService();

  final _scanController = StreamController<List<ItagDevice>>.broadcast();
  final _connectionController =
      StreamController<ItagConnectionState>.broadcast();

  @override
  Stream<List<ItagDevice>> get scanResults => _scanController.stream;

  @override
  Future<void> startScan({Duration timeout = const Duration(seconds: 5)}) async {
    // No automatic fake devices unless UI adds them manually.
  }

  @override
  Future<void> stopScan() async {
    // Nothing to do in debug mode.
  }

  @override
  Future<void> connect(ItagDevice device) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _connectionController.add(ItagConnectionState.connected);
  }

  @override
  Future<void> disconnect(ItagDevice device) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _connectionController.add(ItagConnectionState.disconnected);
  }

  @override
  Stream<ItagConnectionState> connectionStateFor(ItagDevice device) {
    return _connectionController.stream;
  }

  @override
  Future<void> beep(ItagDevice device) async {
    if (!device.capabilities.canBeep) {
      throw UnsupportedError("Debug device does not support beeping");
    }

    // Simulate a short delay and log the action
    await Future.delayed(const Duration(milliseconds: 150));
    print("Beep");
  }

  @override
  ItagDevice createDebugDevice() {
    return ItagDevice(
      id: "debug-001",
      name: "Debug iTag",
      rssi: -55,
      backendDevice: null,
      capabilities: ItagCapabilities(
        canBeep: true,
      ),
    );
  }
}
