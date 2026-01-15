import 'package:flutter/material.dart';
import '../services/ble_service.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isScanning = false;

  // TODO: replace with real device model later
  final List<String> _devices = [];

  Future<void> _onScanPressed() async {
    setState(() {
      _isScanning = true;
      _devices.clear();
    });

    // Start real BLE scan
    await BleService.instance.startScan();

    // Listen for scan results
    BleService.instance.scanResults.listen((results) {
      setState(() {
        _devices
          ..clear()
          ..addAll(results.map((r) => r.device.name.isNotEmpty
              ? r.device.name
              : r.device.id.id));
      });
    });

    // Stop scanning after timeout
    await Future.delayed(const Duration(seconds: 5));
    await BleService.instance.stopScan();

    setState(() {
      _isScanning = false;
    });
  }

  void _onDeviceTap(String deviceName) {
    // TODO: navigate to DeviceScreen with the selected device
    // Navigator.pushNamed(context, '/device', arguments: device);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tapped $deviceName (wire this up later)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('iTag Controller'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isScanning ? null : _onScanPressed,
                icon: _isScanning
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(_isScanning ? 'Scanning…' : 'Scan for devices'),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _devices.isEmpty
                ? const Center(
                    child: Text(
                      'No devices found yet.\nTap “Scan for devices” to begin.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.separated(
                    itemCount: _devices.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final name = _devices[index];
                      return ListTile(
                        title: Text(name),
                        leading: const Icon(Icons.bluetooth),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _onDeviceTap(name),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
