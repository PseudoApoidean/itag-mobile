import 'package:flutter/material.dart';
import '../models/itag_device.dart';
import '../services/ble_service.dart';

class DeviceScreen extends StatefulWidget {
  final ItagDevice device;

  const DeviceScreen({super.key, required this.device});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  bool _connecting = false;
  bool _connected = false;

  Future<void> _connect() async {
    setState(() => _connecting = true);

    try {
      await BleService.instance.connect(widget.device.device);
      setState(() => _connected = true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection failed: $e')),
      );
    } finally {
      setState(() => _connecting = false);
    }
  }

  Future<void> _disconnect() async {
    await BleService.instance.disconnect(widget.device.device);
    setState(() => _connected = false);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;

    return Scaffold(
      appBar: AppBar(
        title: Text(d.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device ID: ${d.id}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('RSSI: ${d.rssi}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),

            // Connection button
            Center(
              child: ElevatedButton(
                onPressed: _connecting
                    ? null
                    : _connected
                        ? _disconnect
                        : _connect,
                child: _connecting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_connected ? 'Disconnect' : 'Connect'),
              ),
            ),

            const SizedBox(height: 32),

            // Placeholder for future iTag actions
            if (_connected)
              const Text(
                'Connected! Actions will appear here soon.',
                style: TextStyle(fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }
}
