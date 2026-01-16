import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/itag_device.dart';
import '../services/ble/ble_service.dart';

class DebugConfig {
  // Enabled only in debug builds
  static bool enabled = kDebugMode;

  // Runtime toggle
  static bool showDebugTools = false;
}