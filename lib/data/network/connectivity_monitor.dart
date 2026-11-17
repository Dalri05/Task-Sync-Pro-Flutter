import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Porta: o app só precisa saber "tem internet ou não".
abstract class ConnectivityMonitor {
  Future<bool> get isOnline;

  /// Emite só quando o estado muda e se estabiliza (sem oscilações curtas).
  Stream<bool> get onChanged;
}

/// Adapter do `connectivity_plus` (que devolve a lista de conexões ativas,
/// ex.: wifi + vpn, e emite `none` de passagem ao trocar de rede) para a porta
/// [ConnectivityMonitor].
class ConnectivityPlusMonitor implements ConnectivityMonitor {
  final Future<List<ConnectivityResult>> Function() _check;
  final Stream<List<ConnectivityResult>> _changes;
  final Duration debounce;

  ConnectivityPlusMonitor({
    Connectivity? connectivity,
    Future<List<ConnectivityResult>> Function()? check,
    Stream<List<ConnectivityResult>>? changes,
    this.debounce = const Duration(seconds: 1),
  })  : _check = check ?? (connectivity ?? Connectivity()).checkConnectivity,
        _changes =
            changes ?? (connectivity ?? Connectivity()).onConnectivityChanged;

  static bool anyOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> get isOnline async => anyOnline(await _check());

  @override
  Stream<bool> get onChanged {
    late final StreamController<bool> out;
    StreamSubscription<List<ConnectivityResult>>? sub;
    Timer? timer;
    bool? last;
    out = StreamController<bool>(
      onListen: () {
        sub = _changes.listen((results) {
          final online = anyOnline(results);
          timer?.cancel();
          timer = Timer(debounce, () {
            if (online == last) return;
            last = online;
            out.add(online);
          });
        });
      },
      onCancel: () {
        timer?.cancel();
        return sub?.cancel();
      },
    );
    return out.stream;
  }
}
