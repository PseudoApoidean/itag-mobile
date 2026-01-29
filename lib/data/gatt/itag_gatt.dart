import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// GATT definitions for classic iTag devices.
class ItagGatt {
  // Primary iTag service (custom)
  static final serviceAlert = Guid("0000ffe0-0000-1000-8000-00805f9b34fb");

  // Characteristic used to trigger beeps/alerts
  static final charAlert = Guid("0000ffe1-0000-1000-8000-00805f9b34fb");

  // iTag alert commands
  static const List<int> cmdAlertOn = [0x01];
  static const List<int> cmdAlertOnAlt = [0x02]; // used by some clones
}
