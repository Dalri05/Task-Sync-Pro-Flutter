import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:to_do_app/model/task_sync_state.dart';

/// [TaskSyncChip] que se atualiza sozinho quando a fila de envio ou a
/// conexão mudam.
///
/// Precisa do próprio `Obx`: os itens de um `ListView.builder` são montados
/// depois do `Obx` da lista, então ele não percebe mudanças em
/// [pendingKeys]/[isOnline] e o chip ficava parado no estado antigo
/// (ex.: "Enviada" numa task recém-criada offline).
class LiveTaskSyncChip extends StatelessWidget {
  final String? taskKey;
  final RxSet<String> pendingKeys;
  final RxBool isOnline;

  const LiveTaskSyncChip({
    super.key,
    required this.taskKey,
    required this.pendingKeys,
    required this.isOnline,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => TaskSyncChip(
          state: TaskSyncState.of(
            pending: pendingKeys.contains(taskKey),
            online: isOnline.value,
          ),
        ));
  }
}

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
