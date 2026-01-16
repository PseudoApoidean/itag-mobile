import 'package:flutter/material.dart';
import 'package:itag_mobile/services/itag/itag_device_controller.dart';
import 'package:itag_mobile/services/itag_actions.dart';

class ItagActionsBar extends StatelessWidget {
  final List<ItagAction> actions;
  final ItagDeviceController controller;

  const ItagActionsBar({
    super.key,
    required this.actions,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return Text(
        "No actions available for this device.",
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: actions.map((action) {
        if (action is BeepAction) {
          return _ActionButton(
            icon: Icons.volume_up,
            label: "Beep",
            onPressed: () => action.execute(controller),
          );
        }

        // Future actions go here
        return const SizedBox.shrink();
      }).toList(),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
