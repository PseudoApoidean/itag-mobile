import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Standard Bluetooth SIG GATT definitions.
class SigGatt {
  // Battery Service
  static final serviceBattery = Guid("0000180f-0000-1000-8000-00805f9b34fb");

  // Battery Level Characteristic
  static final charBatteryLevel = Guid("00002a19-0000-1000-8000-00805f9b34fb");
}
