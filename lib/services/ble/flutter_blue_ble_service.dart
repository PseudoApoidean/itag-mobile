import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:developer' as dev;

import '../../data/gatt/itag_gatt.dart';
import '../../data/gatt/sig_gatt.dart';

import '../../models/connection_state.dart';
import '../../models/itag_capabilities.dart';
import '../../models/itag_device.dart';
import '../itag/itag_capability_detector.dart';
import 'ble_service.dart';

class FlutterBlueBleService implements BleService {
  FlutterBlueBleService._();
  static final FlutterBlueBleService instance = FlutterBlueBleService._();

  // Registry of devices (id -> ItagDevice)
  final Map<String, ItagDevice> _devices = {};

  // Cache of detected capabilities (id -> ItagCapabilities)
  final Map<String, ItagCapabilities> _capabilitiesCache = {};

  // Optional: cache discovered services per device to avoid repeated discovery
  final Map<String, List<BluetoothService>> _servicesCache = {};

  ItagDevice _fromScanResult(ScanResult result) {
    final device = result.device;

    final itag = ItagDevice(
      id: device.remoteId.str,
      name: device.platformName.isNotEmpty ? device.platformName : device.remoteId.str,
      rssi: result.rssi,
      backendDevice: device,
      capabilities: const ItagCapabilities.empty(),
    );

    _devices[itag.id] = itag;
    return itag;
  }  

  @override
  Stream<List<ItagDevice>> get scanResults =>
    FlutterBluePlus.scanResults.map(
      (results) {
      dev.log(
        'Raw scan results: ${results.length}',
        name: 'SCAN',
      );

      for (final r in results) {
        dev.log(
          'Raw device: ${r.device.remoteId} | RSSI: ${r.rssi}',
          name: 'SCAN',
        );
      }

      final mapped = results.map((r) {
        try {
          final device = _fromScanResult(r);
          dev.log(
            'Mapped device: ${device.id}',
            name: 'SCAN',
          );
          return device;
        } catch (e, st) {
          dev.log(
            'Failed to map ScanResult: $e',
            name: 'SCAN',
            error: e,
            stackTrace: st,
          );
          return null;
        }
      }).where((d) => d != null).toList();

      dev.log(
        'Final mapped list count: ${mapped.length}',
        name: 'SCAN',
      );

      return mapped.cast<ItagDevice>();
    }
  );

  @override
  Future<void> startScan({Duration timeout = const Duration(seconds: 5)}) {
    dev.log(
      'startScan(timeout: $timeout)',
      name: 'BLE',
    );

    return FlutterBluePlus.startScan(
      timeout: timeout,
      androidUsesFineLocation: true,
      androidScanMode: AndroidScanMode.lowLatency);
  }

  @override
  Future<void> stopScan() {
    dev.log(
      'stopScan() called',
      name: 'BLE',
    );

    return FlutterBluePlus.stopScan();
  }

  @override
  ItagDevice getDevice(String id) => _devices[id]!;

  @override
  Future<void> connect(ItagDevice device) async {
    final backend = device.backendDevice as BluetoothDevice;

    try {
      await backend.connect(autoConnect: false);
    } catch (_) {}

    // Discover services (cache them)
    final services = await backend.discoverServices();
    _servicesCache[device.id] = services;

    // Detect capabilities from services (use your detector)
    final caps = ItagCapabilityDetector.fromServices(services);

    // Cache capabilities
    _capabilitiesCache[device.id] = caps;

    // Update stored device with detected capabilities
    final updated = ItagDevice(
      id: device.id,
      name: device.name,
      rssi: device.rssi,
      backendDevice: device.backendDevice,
      capabilities: caps,
    );

    _devices[device.id] = updated;
  }

  @override
  Future<void> disconnect(ItagDevice device) async {
    final backend = device.backendDevice as BluetoothDevice;
    try {
      await backend.disconnect();
    } catch (_) {}

    // Invalidate caches for this device
    _capabilitiesCache.remove(device.id);
    _servicesCache.remove(device.id);

    // Update stored device to reflect no capabilities
    final existing = _devices[device.id];
    if (existing != null) {
      _devices[device.id] = ItagDevice(
        id: existing.id,
        name: existing.name,
        rssi: existing.rssi,
        backendDevice: existing.backendDevice,
        capabilities: const ItagCapabilities.empty(),
      );
    }
  }

  @override
  Stream<ItagConnectionState> connectionStateFor(ItagDevice device) {
    final backend = device.backendDevice as BluetoothDevice;

    return backend.connectionState.map((state) {
      switch (state) {
        case BluetoothConnectionState.connected:
          return ItagConnectionState.connected;
        default:
          return ItagConnectionState.disconnected;
      }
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
  Future<int> readBattery(ItagDevice device) async {
    final backend = device.backendDevice as BluetoothDevice;
    final services = await backend.discoverServices();

    BluetoothCharacteristic? batteryChar;

    // Prefer explicit Battery Service match
    for (final s in services) {
      if (s.uuid.toString().toLowerCase() == ItagGatt.serviceBattery.toString().toLowerCase()) {
        for (final c in s.characteristics) {
          if (ItagGatt.isBatteryCharacteristic(c.uuid)) {
            batteryChar = c;
            break;
          }
        }
        if (batteryChar != null) break;
      }
    }

    // Fallback: scan all characteristics for battery characteristic
    if (batteryChar == null) {
      for (final s in services) {
        for (final c in s.characteristics) {
          if (ItagGatt.isBatteryCharacteristic(c.uuid)) {
            batteryChar = c;
            break;
          }
        }
        if (batteryChar != null) break;
      }
    }

    if (batteryChar == null) {
      throw StateError('Battery characteristic not found on device ${device.id}');
    }

    final value = await batteryChar.read();
    if (value.isEmpty) return 0;
    return value.first.clamp(0, 100);
  }

  @override
  ItagDevice? createDebugDevice() {
    return null;
  }

  @override
  void clearDebugDevices() {}
}
