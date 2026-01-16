import 'dart:async';
import '../../models/itag_device.dart';
import '../../models/connection_state.dart';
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
    // Option B: Do NOT emit fake devices automatically.
    // Scanning produces no results unless the UI manually adds one.
  }

  @override
  Future<void> stopScan() async {
    // Nothing to do in debug mode.
  }

  @override
  Future<void> connect(ItagDevice device) async {
    // Simulate a short connection delay.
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
  ItagDevice createDebugDevice() {
    return ItagDevice(
      id: "debug-001",
      name: "Debug iTag",
      rssi: -55,
      backendDevice: null, // No plugin device in debug mode
    );
  }
}
