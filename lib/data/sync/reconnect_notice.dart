/// Detecta a volta da internet: só a passagem de offline para online conta.
/// O primeiro valor recebido é a linha de base (abertura do app não é "volta").
class ReconnectTracker {
  bool? _online;

  /// Retorna true uma única vez por queda de conexão.
  bool update(bool online) {
    final reconnected = _online == false && online;
    _online = online;
    return reconnected;
  }
}

/// Resultado do envio logo após a conexão voltar, para o aviso único.
class ReconnectNotice {
  final int sent;
  final int remaining;

  const ReconnectNotice._(this.sent, this.remaining);

  bool get allSent => remaining == 0;

  /// `null` quando não havia nada pendente: não há o que avisar.
  static ReconnectNotice? after({required int before, required int remaining}) {
    if (before <= 0) return null;
    final left = remaining < 0 ? 0 : remaining;
    final sent = (before - left).clamp(0, before);
    return ReconnectNotice._(sent, left);
  }
}
