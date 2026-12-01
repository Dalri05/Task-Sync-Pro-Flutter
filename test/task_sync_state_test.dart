import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:to_do_app/model/task_sync_state.dart';
import 'package:to_do_app/res/translations/app_translations.dart';
import 'package:to_do_app/view/home%20page/components/task_sync_chip.dart';

void main() {
  group('TaskSyncState.of', () {
    test('fora da fila = enviada, com ou sem internet', () {
      expect(
          TaskSyncState.of(pending: false, online: true), TaskSyncState.sent);
      expect(
          TaskSyncState.of(pending: false, online: false), TaskSyncState.sent);
    });
    test('na fila sem internet = guardada', () {
      expect(
          TaskSyncState.of(pending: true, online: false), TaskSyncState.saved);
    });
    test('na fila com internet = aguardando envio', () {
      expect(
          TaskSyncState.of(pending: true, online: true), TaskSyncState.waiting);
    });
  });

  testWidgets('chip mostra o texto de cada estado em português',
      (tester) async {
    for (final entry in {
      TaskSyncState.saved: 'Guardada no aparelho',
      TaskSyncState.waiting: 'Aguardando envio',
      TaskSyncState.sent: 'Enviada',
    }.entries) {
      await tester.pumpWidget(GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('pt', 'BR'),
        home: Scaffold(body: TaskSyncChip(state: entry.key)),
      ));
      expect(find.text(entry.value), findsOneWidget);
    }
  });

  // Regressão: o chip dentro de um ListView.builder não acompanhava a fila
  // nem a conexão, porque os itens são montados fora do Obx da lista.
  testWidgets('chip na lista acompanha a fila de envio e a conexão',
      (tester) async {
    final pendingKeys = <String>{'t1'}.obs;
    final isOnline = false.obs;
    await tester.pumpWidget(GetMaterialApp(
      translations: AppTranslations(),
      locale: const Locale('pt', 'BR'),
      home: Scaffold(
        body: ListView.builder(
          itemCount: 1,
          itemBuilder: (_, __) => LiveTaskSyncChip(
            taskKey: 't1',
            pendingKeys: pendingKeys,
            isOnline: isOnline,
          ),
        ),
      ),
    ));
    expect(find.text('Guardada no aparelho'), findsOneWidget);

    isOnline.value = true;
    await tester.pump();
    expect(find.text('Aguardando envio'), findsOneWidget);

    pendingKeys.remove('t1');
    await tester.pump();
    expect(find.text('Enviada'), findsOneWidget);
  });
}
