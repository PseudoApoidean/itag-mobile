import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../data/gatt/itag_gatt.dart';
import '../../data/gatt/sig_gatt.dart';
import '../../models/itag_capabilities.dart';

class ItagCapabilityDetector {
  static ItagCapabilities fromServices(List<BluetoothService> services) {
    bool canBeep = false;
    bool canReadBattery = false;

    for (final service in services) {
      if (service.uuid == ItagGatt.serviceAlert) {
        canBeep = true;
      }
      if (service.uuid == SigGatt.serviceBattery) {
        canReadBattery = true;
      }
    }

    return ItagCapabilities(
      canBeep: canBeep,
      canReadBattery: canReadBattery,
    );
  }
}
