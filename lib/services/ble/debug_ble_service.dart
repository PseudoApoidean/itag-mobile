import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;

import '../../models/connection_state.dart';
import '../../models/itag_capabilities.dart';
import '../../models/itag_device.dart';
import 'ble_service.dart';

class DebugBleService implements BleService {
  DebugBleService();

  // In-memory registry to mirror the real implementation
  final Map<String, ItagDevice> _devices = {};

  // Single stream that emits the current list of discovered devices
  final _scanController = StreamController<List<ItagDevice>>.broadcast();

  // Per-device connection state controllers so callers can subscribe per device
  final Map<String, StreamController<ItagConnectionState>> _connectionControllers =
      {};

  @override
  Stream<List<ItagDevice>> get scanResults => _scanController.stream;

  @override
  Future<void> startScan({Duration timeout = const Duration(seconds: 1)}) async {
    // Clear previous scan results to mimic a fresh BLE scan 
    _devices.clear(); 
    
    // Emit empty list immediately so listeners know a new scan started 
    _scanController.add([]);

    // Simulate a short scan that discovers a single debug device.
    // This mirrors the real service which would populate an internal registry.
    final dev = createDebugDevice();
    _devices[dev.id] = dev;

    // Ensure a connection controller exists for this device
    _connectionControllers.putIfAbsent(
      dev.id,
      () => StreamController<ItagConnectionState>.broadcast()
    );

    // Emit the current list of devices
    _scanController.add(_devices.values.toList());

    // Optionally auto-stop after timeout to mimic real scanning behavior
    if (timeout > Duration.zero) {
      Future.delayed(timeout, () {
        // no-op for now; stopScan is a no-op in debug mode
      });
    }
  }

  @override
  Future<void> stopScan() async {
    // Nothing to do in debug mode; keep discovered devices in registry
  }

  @override
  ItagDevice getDevice(String id) {
    final dev = _devices[id];
    if (dev == null) {
      throw StateError('Device with id $id not found in DebugBleService');
    }
    return dev;
  }

  @override
  Future<void> connect(ItagDevice device) async {
    // Simulate connection delay
    await Future.delayed(const Duration(milliseconds: 300));

    // Simulate capability detection and update the stored device
    final caps = ItagCapabilities(
      canBeep: device.capabilities.canBeep,
      canReadBattery: device.capabilities.canReadBattery,
    );

    final updated = ItagDevice(
      id: device.id,
      name: device.name,
      rssi: device.rssi,
      backendDevice: device.backendDevice,
      capabilities: caps,
    );

    _devices[device.id] = updated;

    // Ensure a controller exists and emit connected state
    final controller = _connectionControllers.putIfAbsent(
      device.id,
      () => StreamController<ItagConnectionState>.broadcast(),
    );
    controller.add(ItagConnectionState.connected);
  }

  @override
  Future<void> disconnect(ItagDevice device) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final controller = _connectionControllers.putIfAbsent(
      device.id,
      () => StreamController<ItagConnectionState>.broadcast(),
    );
    controller.add(ItagConnectionState.disconnected);
  }

  @override
  Stream<ItagConnectionState> connectionStateFor(ItagDevice device) {
    return _connectionControllers
        .putIfAbsent(device.id, () => StreamController<ItagConnectionState>.broadcast())
        .stream;
  }

  @override
  Future<void> beep(ItagDevice device) async {
    final stored = _devices[device.id];
    if (stored == null) {
      throw StateError('Device not found');
    }

    if (!stored.capabilities.canBeep) {
      throw UnsupportedError("Debug device does not support beeping");
    }

    // Simulate a short delay and log the action
    await Future.delayed(const Duration(milliseconds: 150));
    // In debug mode we just print; real implementation would write to GATT
    log("DebugBleService: Beep requested for device ${device.id}");
  }

  @override
  Future<int> readBattery(ItagDevice device) async {
    // Simulate a short read delay and return a fake battery percentage.
    await Future.delayed(const Duration(milliseconds: 150));
    return 87; // debug/fake battery percent
  }

  int _debugCounter = 0; // Add this field to your class

  @override
  ItagDevice createDebugDevice() {
    // Increment counter and format as a 3‑digit ID
    final id = 'debug-${(_debugCounter++).toString().padLeft(3, '0')}';

    final dev = ItagDevice(
      id: id,
      name: 'Debug iTag $id',
      rssi: (-40 - math.Random().nextInt(40)).toInt(),
      backendDevice: null,
      capabilities: const ItagCapabilities(
        canBeep: true,
        canReadBattery: true,
      ),
    );

    // Store in registry so getDevice and other methods behave like the real service
    _devices[dev.id] = dev;

    // Ensure a connection controller exists
    _connectionControllers.putIfAbsent(
      dev.id,
      () => StreamController<ItagConnectionState>.broadcast(),
    );

    // Emit the updated list so the UI sees the new device immediately 
    _scanController.add(_devices.values.toList());
    
    return dev;
  }
  
  @override
  void clearDebugDevices() {
    _devices.clear();
    _scanController.add([]);
  }
}
