// lib/services/itag_actions.dart
import 'package:flutter/material.dart';
import '../models/itag_action.dart';
import '../models/itag_device.dart';
import '../models/itag_capability_keys.dart';
import 'itag/itag_device_controller.dart';

List<ItagAction> actionsForDevice(ItagDevice device, ItagDeviceController controller, BuildContext context) {
  final shown = shownCapabilitiesFor(device); // from itag_capability_keys.dart helper
  final actions = <ItagAction>[];

  if (shown[ItagCapabilityKey.canBeep] == true && device.capabilities.canBeep) {
    actions.add(ItagAction(
      id: 'beep',
      label: 'Beep',
      icon: Icons.volume_up,
      capabilityKey: ItagCapabilityKey.canBeep,
      onPressed: () async {
        await controller.beep();
      },
    ));
  }

  if (shown[ItagCapabilityKey.canReadBattery] == true && device.capabilities.canReadBattery) {
    actions.add(ItagAction(
      id: 'read_battery',
      label: 'Read battery',
      icon: Icons.battery_full,
      capabilityKey: ItagCapabilityKey.canReadBattery,
      onPressed: () async {
        try {
          final level = await controller.readBattery();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Battery: $level%')),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Battery read failed: $e')),
          );
        }
      },
    ));
  }

  // Add more capability-driven actions here following the same pattern.

  return actions;
}
