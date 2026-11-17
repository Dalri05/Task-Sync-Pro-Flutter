import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/network/connectivity_monitor.dart';

void main() {
  group('anyOnline', () {
    test('lista vazia ou só none = offline', () {
      expect(ConnectivityPlusMonitor.anyOnline([]), isFalse);
      expect(ConnectivityPlusMonitor.anyOnline([ConnectivityResult.none]),
          isFalse);
    });
    test('qualquer conexão ativa = online (ex.: wifi + vpn)', () {
      expect(
          ConnectivityPlusMonitor.anyOnline(
              [ConnectivityResult.wifi, ConnectivityResult.vpn]),
          isTrue);
    });
  });

  test('isOnline consulta o estado atual', () async {
    final m = ConnectivityPlusMonitor(
        check: () async => [ConnectivityResult.mobile],
        changes: const Stream.empty());
    expect(await m.isOnline, isTrue);
  });

  test('troca de rede (none de passagem) não vira queda nem aviso', () {
    fakeAsync((async) {
      final src = StreamController<List<ConnectivityResult>>();
      final m = ConnectivityPlusMonitor(
          check: () async => [ConnectivityResult.wifi],
          changes: src.stream,
          debounce: const Duration(seconds: 1));
      final seen = <bool>[];
      m.onChanged.listen(seen.add);

      src.add([ConnectivityResult.none]);
      async.elapse(const Duration(milliseconds: 300));
      src.add([ConnectivityResult.mobile]);
      async.elapse(const Duration(seconds: 2));

      expect(seen, [true]); // só o estado final estabilizado
    });
  });

  test('só emite quando o estado muda', () {
    fakeAsync((async) {
      final src = StreamController<List<ConnectivityResult>>();
      final m = ConnectivityPlusMonitor(
          check: () async => [],
          changes: src.stream,
          debounce: const Duration(seconds: 1));
      final seen = <bool>[];
      m.onChanged.listen(seen.add);

      for (final r in [
        ConnectivityResult.wifi,
        ConnectivityResult.mobile,
        ConnectivityResult.none,
        ConnectivityResult.none,
        ConnectivityResult.wifi,
      ]) {
        src.add([r]);
        async.elapse(const Duration(seconds: 2));
      }
      expect(seen, [true, false, true]);
    });
  });
}
