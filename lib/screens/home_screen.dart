import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import '../models/itag_device.dart';
import '../screens/device_screen.dart';
import '../services/ble/ble_service.dart';
import '../debug/debug_config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isScanning = false;
  int _debugTapCount = 0;
  Timer? _debugResetTimer;

  final List<ItagDevice> _devices = [];

  @override
  void initState() {
    super.initState();

    BleService.instance.scanResults.listen((results) {
      setState(() {
        _devices
          ..clear()
          ..addAll(results);
      });
    });
  }

  Future<void> _onScanPressed() async {

    setState(() => _isScanning = true);

    await BleService.instance.startScan();
    await Future.delayed(const Duration(seconds: 5));
    await BleService.instance.stopScan();

    setState(() => _isScanning = false);
  }

  void _onDeviceTap(ItagDevice device) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeviceScreen(device: device),
      ),
    );
  }

 void _handleDebugTap() { 
  if (!DebugConfig.enabled) {
    return;
  }

  _debugTapCount++;
  
  // Cancel previous reset timer and start a new one 
  _debugResetTimer?.cancel(); 
  _debugResetTimer = Timer(const Duration(seconds: 1), () {
    _debugTapCount = 0; 
  }); 
  
  if (_debugTapCount >= 3) { 
    DebugConfig.showDebugTools = !DebugConfig.showDebugTools;
    _debugTapCount = 0; 
    _debugResetTimer?.cancel(); 
    
    ScaffoldMessenger.of(context).showSnackBar( 
      SnackBar( 
        content: Text( 
            DebugConfig.showDebugTools 
            ? "Debug tools enabled" 
            : "Debug tools disabled", 
            ), 
            duration: const Duration(seconds: 1), 
          ), 
        ); 
        
        setState(() {}); 
      } 
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('iTag mobile'),
        actions: [
          // Invisible debug toggle hotspot
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _handleDebugTap,
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.warning, color: Colors.black),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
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

          // ------------------------------------------------------------
          // Debug UI (only visible when debug mode is toggled on)
          // ------------------------------------------------------------
          if (DebugConfig.enabled && DebugConfig.showDebugTools)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final fake = BleService.instance.createDebugDevice();
                        if (fake == null) return;
                      },
                      child: const Text("Generate debug device"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        BleService.instance.clearDebugDevices();
                      },
                      child: const Text("Clear devices"),
                    ),
                  ),
                ],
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
                    separatorBuilder: (_, _) => const Divider(height: 1),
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
          ),
        ],
      ),
    );
  }
}
