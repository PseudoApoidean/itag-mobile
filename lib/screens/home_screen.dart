import 'package:flutter/material.dart';
import '../models/itag_device.dart';
import '../screens/device_screen.dart';
import '../services/ble_service.dart';

// Debug only
// import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isScanning = false;

  final List<ItagDevice> _devices = [];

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
        ..addAll(results);
      });
    });


    // Stop scanning after timeout
    await Future.delayed(const Duration(seconds: 5));
    await BleService.instance.stopScan();

    setState(() {
      _isScanning = false;
    });
  }

  void _onDeviceTap(ItagDevice device) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeviceScreen(device: device),
      ),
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
          // Debug button (safe to remove later) 
          /* 
          ElevatedButton( 
            onPressed: () {
              final fake = ItagDevice( 
                id: "00:11:22:33:44:55", 
                name: "Fake iTag", 
                rssi: -60, 
                device: BluetoothDevice.fromId("00:11:22:33:44:55"), 
              ); 
              
              Navigator.push( 
                context, 
                MaterialPageRoute( 
                  builder: (_) => DeviceScreen(device: fake), 
                ), 
              ); 
            }, 
            child: const Text("Open Fake Device (Debug)"), 
          ), 
          */
          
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
                      final device = _devices[index];
                      return ListTile(
                        title: Text(device.name),
                        subtitle: Text(device.id),
                        leading: const Icon(Icons.bluetooth),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _onDeviceTap(device),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }
}
