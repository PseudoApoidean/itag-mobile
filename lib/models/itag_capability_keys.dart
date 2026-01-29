import 'package:flutter/foundation.dart';
import 'itag_capabilities.dart';
import 'itag_device.dart';

/// Enumerates capability keys so we can treat capabilities generically.
enum ItagCapabilityKey {
  canBeep,
  canReadBattery,
  // add new keys here
}

/// Human friendly labels for UI or logging.
const Map<ItagCapabilityKey, String> itagCapabilityLabels = {
  ItagCapabilityKey.canBeep: 'Beep',
  ItagCapabilityKey.canReadBattery: 'Read battery',
};

/// Default visibility map: which capabilities should be shown to users by default.
/// You can override this at runtime or per-user later.
final Map<ItagCapabilityKey, bool> defaultShownCapabilities = {
  ItagCapabilityKey.canBeep: true,
  ItagCapabilityKey.canReadBattery: true,
};

/// Helper to read a capability value from an ItagCapabilities instance.
bool capabilityValue(ItagCapabilities caps, ItagCapabilityKey key) {
  switch (key) {
    case ItagCapabilityKey.canBeep:
      return caps.canBeep;
    case ItagCapabilityKey.canReadBattery:
      return caps.canReadBattery;
  }
}

/// Return a map of all capability keys -> bool for a device.
Map<ItagCapabilityKey, bool> allCapabilitiesFor(ItagDevice device) {
  final caps = device.capabilities;
  return {
    for (final k in ItagCapabilityKey.values) k: capabilityValue(caps, k),
  };
}

/// Return a map of only the capabilities that are configured to be shown in the UI.
/// `shownConfig` can be `defaultShownCapabilities` or a custom map.
Map<ItagCapabilityKey, bool> shownCapabilitiesFor(
  ItagDevice device, {
  Map<ItagCapabilityKey, bool>? shownConfig,
}) {
  final config = shownConfig ?? defaultShownCapabilities;
  final all = allCapabilitiesFor(device);
  return {
    for (final entry in all.entries)
      if (config[entry.key] == true) entry.key: entry.value,
  };
}

/// Pretty-print helpers (prints to console). Returns the two maps for further use.
Map<String, Map<ItagCapabilityKey, bool>> printCapabilities(
  ItagDevice device, {
  Map<ItagCapabilityKey, bool>? shownConfig,
  void Function(String)? logger,
}) {
  final log = logger ?? (s) => debugPrint(s);
  final all = allCapabilitiesFor(device);
  final shown = shownCapabilitiesFor(device, shownConfig: shownConfig);

  log('All capabilities for device ${device.id}:');
  for (final e in all.entries) {
    log(' - ${itagCapabilityLabels[e.key] ?? e.key}: ${e.value}');
  }

  log('Shown capabilities for device ${device.id}:');
  for (final e in shown.entries) {
    log(' - ${itagCapabilityLabels[e.key] ?? e.key}: ${e.value}');
  }

  return {
    'all': all,
    'shown': shown,
  };
}
