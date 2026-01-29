// lib/models/itag_action.dart
import 'package:flutter/material.dart';
import 'itag_capability_keys.dart';

typedef ItagActionCallback = Future<void> Function();

class ItagAction {
  final String id;
  final String label;
  final IconData icon;
  final ItagCapabilityKey? capabilityKey;
  final ItagActionCallback onPressed;

  const ItagAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.capabilityKey,
  });
}
