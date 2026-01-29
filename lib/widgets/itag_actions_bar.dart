import 'package:flutter/material.dart';
import '../models/itag_action.dart';

class ItagActionsBar extends StatelessWidget {
  final List<ItagAction> actions;

  const ItagActionsBar({required this.actions, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: actions.map((a) {
        return ElevatedButton.icon(
          onPressed: () => a.onPressed(),
          icon: Icon(a.icon),
          label: Text(a.label),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16)),
        );
      }).toList(),
    );
  }
}
