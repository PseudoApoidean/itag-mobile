import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import '../models/itag_device.dart';
import '../models/connection_state.dart';
import '../services/ble/ble_service.dart';
import '../services/itag_actions.dart';
import '../services/itag/itag_device_controller.dart';
import '../widgets/itag_actions_bar.dart';

class DeviceScreen extends StatefulWidget {
  final ItagDevice device;

  const DeviceScreen({super.key, required this.device});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  bool _connecting = false;
  bool _connected = false;

  late ItagDevice device; // local, mutable reference to the current device
  late final ItagDeviceController controller;
  late final Stream<ItagConnectionState> _connectionStream;
  StreamSubscription<ItagConnectionState>? _connectionSub;

  @override
  void initState() {
    super.initState();

    // Initialize the local device first
    device = widget.device;

    // Create a thin controller that wraps the BleService and the device
    controller = ItagDeviceController(BleService.instance, device);

    // Subscribe to connection state for this device id
    _connectionStream = BleService.instance.connectionStateFor(device);
    _connectionSub = _connectionStream.listen((state) {
      setState(() {
        _connected = state == ItagConnectionState.connected;
      });

      // When we become connected, refresh the local device from the BLE service
      // so we pick up detected capabilities.
      if (state == ItagConnectionState.connected) {
        try {
          final updated = BleService.instance.getDevice(device.id);
          log('caps: ${updated.capabilities}');
          log('canReadBattery: ${updated.capabilities.canReadBattery}');

          setState(() => device = updated);
          controller.device = updated;
        } catch (_) {
          // getDevice may throw for some debug implementations; fall back to controller.device
          setState(() => device = controller.device);
        }
      }

      // When disconnected, you may want to reflect that in the UI as well.
      if (state == ItagConnectionState.disconnected) {
        // Optionally refresh device from registry or keep last known state.
      }
    });
  }

  @override
  void dispose() {
    _connectionSub?.cancel();
    super.dispose();
  }

  Future<void> _connect() async {
    setState(() => _connecting = true);

    try {
      // Use the controller to connect; controller.init() calls ble.connect and updates controller.device
      await controller.init();

      // After init, controller.device should be updated with detected capabilities.
      try {
        final updated = BleService.instance.getDevice(device.id);
        setState(() => device = updated);
        controller.device = updated;
      } catch (_) {
        // If getDevice isn't available or throws, fall back to controller.device
        setState(() => device = controller.device);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection failed: $e')),
      );
    } finally {
      setState(() => _connecting = false);
    }
  }

  Future<void> _disconnect() async {
    setState(() => _connecting = true);
    try {
      await BleService.instance.disconnect(device);
      // Optionally refresh device state after disconnect
      try {
        final updated = BleService.instance.getDevice(device.id);
        setState(() => device = updated);
        controller.device = updated;
      } catch (_) {
        // ignore
      }
    } finally {
      setState(() => _connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = device;

    return Scaffold(
      appBar: AppBar(
        title: Text(d.name),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Device Info Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bluetooth, size: 32, color: Colors.blueAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          d.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      _statusChip(),
                    ],
                  ),

                  const SizedBox(height: 8),
                  Text(
                    "ID: ${d.id}",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "RSSI: ${d.rssi}",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 8),
                  _signalBars(d.rssi),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Connect / Disconnect Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _connecting
                  ? null
                  : _connected
                      ? _disconnect
                      : _connect,
              child: _connecting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _connected ? "Disconnect" : "Connect",
                      style: const TextStyle(fontSize: 18),
                    ),
            ),
          ),

          const SizedBox(height: 32),

          if (_connected) ...[
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 8),
              child: Text(
                "Device Actions",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),

            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                // Pass the current device (with updated capabilities) to the actions bar
                // inside DeviceScreen.build where you render the actions card
                child: ItagActionsBar(
                  actions: actionsForDevice(device, controller, context),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusChip() {
    final color = _connected ? Colors.green : Colors.red;
    final text = _connected ? "Connected" : "Disconnected";

    return Chip(
      label: Text(text),
      backgroundColor: color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Widget _signalBars(int rssi) {
    int bars = rssi > -60 ? 3
             : rssi > -75 ? 2
             : 1;

    final heights = [4.0, 10.0, 16.0];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        final active = i < bars;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Container(
            width: 6,
            height: heights[i],
            decoration: BoxDecoration(
              color: active ? Colors.green : Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}