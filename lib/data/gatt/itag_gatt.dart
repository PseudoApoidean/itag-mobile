import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// GATT definitions for classic iTag devices and related helpers.
class ItagGatt {
  // Primary iTag service (custom)
  static final serviceAlert = Guid("0000ffe0-0000-1000-8000-00805f9b34fb");

  // Characteristic used to trigger beeps/alerts
  static final charAlert = Guid("0000ffe1-0000-1000-8000-00805f9b34fb");

  // iTag alert commands
  static const List<int> cmdAlertOn = [0x01];
  static const List<int> cmdAlertOnAlt = [0x02]; // used by some clones

  // Standard Battery Service and Battery Level Characteristic
  // Service UUID 0x180F, Characteristic UUID 0x2A19
  static final serviceBattery = Guid("0000180f-0000-1000-8000-00805f9b34fb");
  static final charBatteryLevel = Guid("00002a19-0000-1000-8000-00805f9b34fb");

  // Optional vendor-specific battery characteristic fragments (add if needed)
  // static final charVendorBattery = Guid("0000xxxx-0000-1000-8000-00805f9b34fb");

  // Helper to test if a Guid matches battery characteristic (loose match)
  static bool isBatteryCharacteristic(Guid g) {
    final s = g.toString().toLowerCase();
    return s.contains('2a19') || s == charBatteryLevel.toString().toLowerCase();
  }
}
