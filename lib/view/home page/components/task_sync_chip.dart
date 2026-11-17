import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:to_do_app/model/task_sync_state.dart';

/// Etiqueta pequena com o estado de envio de uma task.
class TaskSyncChip extends StatelessWidget {
  final TaskSyncState state;

  const TaskSyncChip({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (state) {
      TaskSyncState.saved => (Icons.save_alt, Colors.amberAccent),
      TaskSyncState.waiting => (Icons.sync, Colors.lightBlueAccent),
      TaskSyncState.sent => (Icons.cloud_done, Colors.greenAccent),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 2),
        Text(state.labelKey.tr,
            style: TextStyle(
                color: color, fontSize: 9, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
