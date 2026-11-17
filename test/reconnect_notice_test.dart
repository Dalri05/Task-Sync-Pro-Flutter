import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/sync/reconnect_notice.dart';

void main() {
  group('ReconnectTracker', () {
    test('o primeiro valor é só linha de base, mesmo online', () {
      expect(ReconnectTracker().update(true), isFalse);
    });
    test('avisa uma vez por queda, não a cada evento online', () {
      final t = ReconnectTracker()..update(true);
      expect(t.update(false), isFalse);
      expect(t.update(true), isTrue);
      expect(t.update(true), isFalse);
      expect(t.update(true), isFalse);
    });
    test('abrir o app offline e conectar depois conta como volta', () {
      final t = ReconnectTracker()..update(false);
      expect(t.update(true), isTrue);
    });
    test('nova queda gera novo aviso', () {
      final t = ReconnectTracker()..update(true);
      t.update(false);
      expect(t.update(true), isTrue);
      t.update(false);
      expect(t.update(true), isTrue);
    });
  });

  group('ReconnectNotice.after', () {
    test('sem pendência antes, sem aviso', () {
      expect(ReconnectNotice.after(before: 0, remaining: 0), isNull);
    });
    test('tudo enviado', () {
      final n = ReconnectNotice.after(before: 3, remaining: 0)!;
      expect(n.allSent, isTrue);
      expect(n.sent, 3);
    });
    test('envio parcial informa quantas faltam', () {
      final n = ReconnectNotice.after(before: 3, remaining: 2)!;
      expect(n.allSent, isFalse);
      expect(n.sent, 1);
      expect(n.remaining, 2);
    });
    test('task nova durante o envio não gera contagem negativa', () {
      final n = ReconnectNotice.after(before: 1, remaining: 4)!;
      expect(n.sent, 0);
      expect(n.remaining, 4);
    });
  });
}
