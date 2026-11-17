/// Onde a task está, do ponto de vista de quem a criou/alterou.
enum TaskSyncState {
  /// Só no aparelho e sem conexão: será enviada quando a internet voltar.
  saved,

  /// Na fila de envio, com conexão: o app está (ou vai) tentando enviar.
  waiting,

  /// O servidor já confirmou.
  sent;

  static TaskSyncState of({required bool pending, required bool online}) {
    if (!pending) return sent;
    return online ? waiting : saved;
  }

  String get labelKey => switch (this) {
        saved => 'task_sync_saved',
        waiting => 'task_sync_waiting',
        sent => 'task_sync_sent',
      };
}
