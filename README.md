# Task Sync Pro — Entregas N2 (Sprint 2) e N3 (Sprint 3)

**Repositório:** https://github.com/Dalri05/Task-Sync-Pro-Flutter
**Pipeline de CI (GitHub Actions):** https://github.com/Dalri05/Task-Sync-Pro-Flutter/actions/workflows/ci.yml
**Vídeo da Sprint 2:** https://drive.google.com/file/d/1gHr0P78J9GsrClxtOpR2HSGcAeR6AN6z/view?usp=sharing

## Histórias atendidas no Sprint 2

| # | História / entrega | Pull Request | O que foi feito |
|---|---|---|---|
| 1 | Pipeline de CI | [#1](https://github.com/Dalri05/Task-Sync-Pro-Flutter/pull/1) | Workflow `.github/workflows/ci.yml` roda em todo Pull Request e em todo push na `master`: `dart format` nos arquivos `.dart` alterados, `flutter analyze` e `flutter test` (Flutter 3.38.4). O CI encontrou e corrigiu imports com `Data/` (maiúsculo) que quebravam o build em Linux (sistema case-sensitive). |
| 2 | Perda de tarefas criadas/alteradas offline | [#2](https://github.com/Dalri05/Task-Sync-Pro-Flutter/pull/2) | Tabela local `Tasks` passou a ser a fonte da verdade; toda alteração grava também na fila `PendingUploads` (outbox) na mesma transação. O `TaskSync` só remove a tarefa da fila depois que o Firebase confirma a gravação, e dados remotos não sobrescrevem alterações locais ainda pendentes. |
| 3 | US05 — Refatoração de code smells | [#3](https://github.com/Dalri05/Task-Sync-Pro-Flutter/pull/3) | Correção de 3 code smells: bloco de snackbar de erro duplicado extraído para `FirebaseService.showFirebaseError`; validação dos formulários de login/cadastro centralizada em `lib/utils/form_validation.dart`; controllers de sign in/sign up simplificados. Testes de regressão cobrindo o comportamento anterior. |
| 4 | Sincronização offline e tratamento de falhas | [#4](https://github.com/Dalri05/Task-Sync-Pro-Flutter/pull/4) | Retry da sincronização, recuperação das tarefas pendentes do SQLite, sincronização automática ao recuperar a conexão, indicador de status da sincronização na home (`SyncStatusBadge`) e autenticação reescrita em async/await usando o `uid` do usuário como nó no Firebase. |

## Sprint 3 (N3) — Estado de envio e aviso único ao reconectar

> **Fala do cliente:** "Quando a internet volta, o app me avisa a mesma coisa várias vezes, e às vezes eu fico sem saber se uma tarefa foi mesmo enviada ou se ainda está parada."

**Vídeo da Sprint 3:** [docs/video/Video_N3_Equipe_1_Task-Sync-Pro.mp4](docs/video/Video_N3_Equipe_1_Task-Sync-Pro.mp4) (app rodando no emulador Android com login no Firebase Emulator, legendado, ~6 min)

Detalhes da investigação no código (o que disparava cada aviso e por que o estado não aparecia): [docs/sprint3.md](docs/sprint3.md).

| Pull Request | O que entrou |
|---|---|
| [#5](https://github.com/Dalri05/Task-Sync-Pro-Flutter/pull/5) | Estado de envio por tarefa (T1), aviso único ao reconectar (T2), Adapter do `ConnectivityMonitor`, testes, README e correção do build Android. |
| [#6](https://github.com/Dalri05/Task-Sync-Pro-Flutter/pull/6) | Vídeo regravado com login (tarefas chegando a "Enviada" e aviso com a contagem real), prints do CI e instruções do `adb reverse`. |
| [#8](https://github.com/Dalri05/Task-Sync-Pro-Flutter/pull/8) | Regras do Realtime Database fechadas por usuário, com teste no Firebase Emulator escrito antes da correção e job novo no CI. |

### Papéis na Sprint 3

| Integrante | Papel |
|---|---|
| Leon Fagner | Product Owner (PO) |
| Nicolas Bolduan | Scrum Master (SM) |
| João Vitor Dalri | Dev |
| Júlio César | Dev |
| Eduardo Vinicius | Dev |

### User Stories e critérios de aceite

**T1 — Mostrar o estado de envio de cada tarefa**

**Como** pessoa que usa o app com internet instável, **quero** ver se cada tarefa está guardada no aparelho, aguardando envio ou enviada, **para** saber se ela chegou ao servidor.

| # | Dado que | Quando | Então |
|---|---|---|---|
| CA1 | estou offline | crio ou altero uma tarefa | ela aparece como "Guardada no aparelho". |
| CA2 | estou online e a tarefa ainda não foi confirmada | olho a lista | ela aparece como "Aguardando envio". |
| CA3 | o servidor confirmou | olho a lista | ela aparece como "Enviada". |
| CA4 | há pendências ou falha de envio | estou na home | vejo o indicador com a contagem e posso tocar para tentar de novo. |

**T2 — Aviso único ao reconectar**

**Como** pessoa que usa o app com internet instável, **quero** receber um único aviso quando a conexão voltar, **para** não ver a mesma mensagem repetida.

| # | Dado que | Quando | Então |
|---|---|---|---|
| CA1 | fiquei offline com tarefas pendentes | a conexão volta e o envio termina | recebo um único aviso com quantas foram enviadas e quantas ainda aguardam. |
| CA2 | a rede oscila ou troca (wifi ↔ 4G) | ela se estabiliza | não recebo aviso repetido, e retries automáticos não geram aviso. |
| CA3 | não havia nada pendente | a conexão volta | nenhum aviso aparece. |

### Plano do release

**Objetivo do release:** a pessoa sabe, olhando a lista, se cada tarefa já chegou ao servidor, e quando a internet volta recebe um único aviso com o resultado do envio.

**MVP (o mínimo que resolve o pedido do cliente) — MoSCoW com justificativa**

| # | Item do MVP | MoSCoW | Justificativa |
|---|---|---|---|
| 1 | Estado por tarefa na lista: guardada / aguardando envio / enviada (`TaskSyncState`, `TaskSyncChip`) | Must | Resolve direto o "fico sem saber se a tarefa foi enviada". |
| 2 | Aviso único ao reconectar, com o resultado real do envio (`ReconnectTracker`, `ReconnectNotice`) | Must | Resolve direto o "o app me avisa a mesma coisa várias vezes". |
| 3 | Filtrar oscilação de rede antes de considerar que a conexão voltou (debounce no `ConnectivityMonitor`) | Must | Sem isso, trocar wifi ↔ 4G parece uma queda e o aviso único deixa de ser único. |
| 4 | Indicador de pendências na home com "tocar para tentar de novo" (`SyncStatusBadge`) | Must | Já existia e tinha teste desde a N2, mas nunca foi colocado na tela; custo baixo e atende o CA4 da T1. |
| 5 | Padrão Adapter para a conectividade (item de reuso) | Should | Deixa a regra de reconexão testável sem rede real; é exigido na entrega, mas o app funcionaria sem ele. |
| 6 | Textos novos em português e inglês | Should | O app já é bilíngue (N1); texto só em português quebraria o modo English. |

**O que fica para depois e por quê**

| Item | MoSCoW | Por que ficou fora |
|---|---|---|
| Estado de envio também nos cards de progresso (carrossel do topo) | Could | Repete a informação que já está na lista; não muda o que o cliente consegue ver. |
| Botão "reenviar" em cada tarefa | Could | O toque no indicador da home já reenvia todas as pendentes. |
| Notificação do sistema (push) quando o envio termina com o app fechado | Won't (agora) | Exige permissão extra e trabalho em segundo plano; o pedido é sobre o aviso com o app aberto. |
| Mostrar conflitos de edição para o usuário resolver | Won't (agora) | A regra do `updatedAt` (N2) já resolve sem interação; não foi pedido pelo cliente. |

### Sprint 3

**Sprint Goal:** quando a internet volta, a pessoa recebe um único aviso dizendo quantas tarefas foram enviadas e vê em cada tarefa se ela está guardada no aparelho, aguardando envio ou enviada.

**Backlog com os pontos do Planning Poker**

| ID | Item | Itens do MVP | Pontos | Prioridade | Responsável | Status |
|---|---|---|---|---|---|---|
| T1 | Mostrar o estado de envio de cada tarefa (`TaskSyncState`, `TaskSyncChip`, `DbHelper.pendingKeys()`, badge na home, textos PT/EN, `task_sync_state_test.dart`) | 1 e 4 | 5 | Alta | João Vitor Dalri, Júlio César | Pronto |
| T2 | Aviso único ao reconectar (`ReconnectTracker`, `ReconnectNotice`, `ConnectivityMonitor` com debounce, integração no `HomeController`, `reconnect_notice_test.dart`, `connectivity_monitor_test.dart`) | 2 e 3 | 8 | Alta | João Vitor Dalri | Pronto |
| T5 | Testes, README e `docs/sprint3.md` (transversal a T1 e T2) | 5 | 3 | Média | Júlio César, Eduardo Vinicius | Pronto |
| | **Total** | | **16** | | | |

**Votos do Planning Poker** (cartas reveladas ao mesmo tempo; o valor final é o da rodada de consenso)

Planning Poker – Sprint 3 (cartas: 1, 2, 3, 5, 8, 13)

Leon Fagner (PO):  T1 5 / T2 8 / T5 3
Nicolas Bolduan (SM):  T1 3 / T2 8 / T5 2
João Vitor Dalri (Dev):  T1 5 / T2 13 / T5 3
Júlio César (Dev):  T1 5 / T2 8 / T5 5
Eduardo Vinicius (Dev):  T1 3 / T2 8 / T5 3

![Votação do Planning Poker](docs/img/planning-poker.png)

**Definition of Done (DoD)** — um item só está pronto quando:

1. Atende todos os critérios de aceite da sua User Story.
2. Todo código novo tem teste automatizado, e `flutter test` passa.
3. `flutter analyze --no-fatal-infos` passa sem erros e os arquivos alterados estão formatados com `dart format`.
4. Entrou por Pull Request revisado por outro integrante, com o CI (GitHub Actions) verde.
5. Os textos novos existem em português e em inglês.
6. Foi conferido no emulador ou celular, online e offline, sem quebrar o que já funcionava na N1 e na N2.
7. Está documentado neste README.

### Item de reuso — padrão Adapter

* **Problema real:** o `HomeController` usava o `connectivity_plus` direto. Esse pacote devolve uma **lista** de conexões (ex.: wifi + vpn) e, ao trocar de wifi para 4G, emite `none` de passagem. O controller tratava cada evento como "a internet voltou", o que causava os avisos repetidos, e a regra não tinha como ser testada sem rede de verdade.
* **Padrão escolhido:** Adapter. A porta `ConnectivityMonitor` expõe só o que o app precisa (`Future<bool> isOnline` e `Stream<bool> onChanged`). O adapter `ConnectivityPlusMonitor` traduz a API do `connectivity_plus` para essa porta e aplica um *debounce* de 1 s, emitindo só quando o estado muda e se estabiliza.
* **Onde:** [`lib/data/network/connectivity_monitor.dart`](lib/data/network/connectivity_monitor.dart), usado pelo `HomeController`, que agora depende só de "online/offline".
* **Teste que protege:** [`test/connectivity_monitor_test.dart`](test/connectivity_monitor_test.dart).
  * `anyOnline` fixa a regra antiga, que tem de continuar valendo: qualquer conexão diferente de `none` conta como online (inclusive wifi + vpn); lista vazia ou só `none` é offline.
  * Troca de rede com `none` de passagem não vira queda nem aviso.
  * Só emite quando o estado muda (wifi → 4G não emite de novo).
* **Ordem dos testes (com franqueza):** a regra antiga estava escrita dentro do `HomeController`, sem teste. O teste de regressão dela (`anyOnline`) foi escrito no mesmo commit da extração, e não num commit anterior. Ele continua passando depois da mudança.

### Regras de segurança do Firebase

* **Problema:** o `database.rules.json` tinha `".read": true` e `".write": true` na raiz. Qualquer pessoa, mesmo sem login, conseguia ler e apagar as tarefas de todas as contas (apontado na avaliação da N2).
* **Correção:** cada conta só lê e grava o próprio nó, que são os únicos caminhos que o app usa (`Tasks/<uid>` e `Users/<uid>`). Todo o resto é negado.

```json
"Tasks": { "$uid": { ".read": "auth != null && auth.uid === $uid", ".write": "auth != null && auth.uid === $uid" } },
"Users": { "$uid": { ".read": "auth != null && auth.uid === $uid", ".write": "auth != null && auth.uid === $uid" } }
```

* **Teste:** [`test_firebase_rules/database_rules.test.mjs`](test_firebase_rules/database_rules.test.mjs) roda contra o Firebase Emulator de verdade: cria duas contas no Auth Emulator e lê/grava pela API REST do banco com o token de cada uma. São 5 casos: a conta grava e lê as próprias tarefas e o próprio perfil; não lê nem grava as de outra conta; sem login nada é lido ou gravado; ninguém lista todas as contas.
* **Ordem (teste antes da correção):** o teste e o job "Firebase rules" do CI entraram primeiro, no commit `12719b4`, ainda com as regras abertas. O CI desse commit ficou vermelho, com 3 dos 5 casos falhando ([execução no GitHub Actions](https://github.com/Dalri05/Task-Sync-Pro-Flutter/actions/runs/47947271510)). As regras foram corrigidas no commit seguinte, e o mesmo teste passou.
* **App conferido com as regras novas:** no emulador Android, o cadastro grava o perfil, a tarefa criada online chega a "Enviada" e a criada em modo avião sobe ao reconectar, sem nenhum erro de permissão.

### Resultado do `flutter test`

![flutter test passando](docs/img/flutter-test.png)

O CI roda `flutter analyze` e `flutter test` em todo Pull Request e em todo push na `master`: [GitHub Actions](https://github.com/Dalri05/Task-Sync-Pro-Flutter/actions/workflows/ci.yml).

Execução do CI na `master` depois do merge do PR #5 (commit `c9d6898`), com todos os passos verdes:

![CI verde na master](docs/img/ci-master.png)

![Passos do job Analyze & Test](docs/img/ci-steps.png)

### Resultado da Sprint 3

* **Sprint Goal atingido.** Cada tarefa da lista mostra "Guardada no aparelho", "Aguardando envio" ou "Enviada"; o indicador de pendências aparece na home e reenvia ao ser tocado; ao voltar a internet sai um único aviso com quantas foram enviadas e quantas ainda aguardam, troca de rede não repete o aviso e nenhum aviso aparece quando não havia pendências.
* **Correções feitas na revisão:**
  * O chip de estado ficava parado no valor antigo, porque os itens do `ListView.builder` são montados fora do `Obx` da lista (ex.: uma tarefa criada offline podia aparecer como "Enviada"). Cada chip agora tem o próprio `Obx` (`LiveTaskSyncChip`), com teste de regressão em `test/task_sync_state_test.dart`.
  * O monitor de conexão só era ligado com usuário logado no Firebase; sem sessão, a tarefa nunca aparecia como "Guardada no aparelho" e não havia aviso ao reconectar. Agora `_startConnectivity()` roda sempre, separado do `_startSync()`.
  * O app não compilava para Android com o Flutter 3.38 (versão do CI): a pasta `android` usava o formato antigo do Gradle e alguns plugins usavam a API removida do Flutter (v1 embedding). Migramos para o bloco `plugins {}` (AGP 8.11, Kotlin 2.2, Gradle 8.14), atualizamos as dependências dentro das faixas do `pubspec.yaml`, subimos `flutter_timezone` (3.0.1) e `firebase_auth` (4.20), removemos `sign_in_with_apple` (não era usado) e liberamos HTTP só no build de debug para o Firebase Emulator.
* **O que ficou de fora:** os itens Could e Won't do plano do release (estado nos cards do carrossel, botão de reenviar por tarefa, push com o app fechado, tela de conflitos), porque não mudam o que o cliente pediu.
* **Limitações conhecidas:**
  * O aviso aparece só com o app aberto (com o app fechado, as pendências sobem na próxima abertura, sem aviso).
  * Se o envio falhar logo depois de reconectar, o aviso mostra "0 enviadas, N aguardando" e o indicador da home fica disponível para tentar de novo.
  * A primeira versão do vídeo (entregue em 01/12) foi gravada sem login, então as tarefas não chegavam a "Enviada". O vídeo atual foi regravado com login: cadastro no app, tarefa criada online chegando a "Enviada", duas tarefas criadas em modo avião, um único aviso "2 tarefa(s) enviada(s)" ao reconectar e as tarefas conferidas no Realtime Database do Firebase Emulator.
  * Revisão dos PRs: os PRs #5 e #6 foram abertos pelo Júlio César e mergeados pelo João Vitor Dalri, com o CI verde, mas sem a aprovação formal ("Approve") registrada no GitHub. O PR #8 só foi mergeado depois do "Approve" de outro integrante.
* **N1 e N2 continuam funcionando:** no vídeo aparecem cadastro e login, criar tarefa (com prioridade, categoria e data), alterar status, filtro de prioridade, dashboard, troca de idioma e excluir tarefa. Todos os 153 testes automáticos passam.
* **Vídeo:** [docs/video/Video_N3_Equipe_1_Task-Sync-Pro.mp4](docs/video/Video_N3_Equipe_1_Task-Sync-Pro.mp4)

### Como rodar o app (Android + Firebase Emulator)

O app usa o Firebase Emulator local (`useFirebaseEmulator = true` em `lib/main.dart`), não um projeto Firebase real.

```bash
npx firebase-tools emulators:start --project demo-tasksync --only auth,database
flutter run            # com um emulador Android aberto
```

O plugin `google-services` do Gradle exige um `android/app/google-services.json` (não versionado). Para o Firebase Emulator basta um arquivo de demonstração com `project_id` `demo-tasksync` e `package_name` `com.codsoft.to_do_app`.

**Emulador Android + reconexão:** depois de uma queda de rede, o SDK do Realtime Database reconecta no endereço que o Firebase Emulator informa sobre si mesmo (`127.0.0.1:9000`). Dentro do emulador Android esse endereço é o próprio celular, e os envios ficam presos em "Aguardando envio" até o app ser reaberto. Para testar a reconexão, encaminhe as portas do celular para o computador:

```bash
adb reverse tcp:9000 tcp:9000
adb reverse tcp:9099 tcp:9099
```

Como o `adb reverse` passa pelo cabo do adb (e não pela rede do celular), tire-o com `adb reverse --remove-all` antes de ligar o modo avião e coloque de novo antes de desligar. Com um projeto Firebase real isso não acontece.

## Como rodar os testes

Pré-requisitos: Flutter 3.38.4 (stable). Os testes do banco local usam `sqflite_common_ffi`, que precisa da `libsqlite3` do sistema (no macOS já vem instalada; no Linux: `sudo apt-get install libsqlite3-dev`).

```bash
flutter pub get
flutter test                                   # todos os testes (153)

# regras do Firebase (precisa de Node 18+ e Java 11+)
npx firebase-tools emulators:exec --project demo-tasksync --only auth,database "node --test test_firebase_rules/database_rules.test.mjs"
flutter test test/task_sync_test.dart          # um arquivo específico
flutter analyze --no-fatal-infos               # análise estática (mesmo critério do CI)
```

| Arquivo | O que cobre |
|---|---|
| `test/task_sync_test.dart` | Fila de sincronização: só remove da fila após confirmação, retry, falhas e timeout |
| `test/db_helper_test.dart` | Banco SQLite em memória: tarefas offline, outbox, migração de pendentes |
| `test/sync_status_badge_test.dart` | Indicador de status da sincronização |
| `test/auth_form_validation_test.dart` | Validação dos formulários de login e cadastro (US05) |
| `test/firebase_error_snackbar_test.dart` | Snackbar padrão de erros do Firebase (US05) |
| `test/task_status_test.dart` | Status da tarefa: A fazer / Em progresso / Concluído |
| `test/task_filter_test.dart` | Filtros de tarefas da home |
| `test/task_stats_test.dart` | Cálculos do dashboard de estatísticas |
| `test/dashboard_widgets_test.dart` | Widgets do dashboard e regressão de layout |
| `test/task_sync_state_test.dart` | Sprint 3 / T1: estado de envio de cada tarefa e chip que acompanha a fila e a conexão |
| `test/reconnect_notice_test.dart` | Sprint 3 / T2: aviso único ao reconectar e contagem de enviadas/pendentes |
| `test/connectivity_monitor_test.dart` | Sprint 3 / item de reuso: Adapter do `connectivity_plus` com debounce |

O mesmo conjunto roda automaticamente no pipeline de CI a cada Pull Request.

---

# Beautiful Task Scheduler App

Welcome to the Beautiful Task Scheduler App repository! This Flutter-based task management application combines elegant design with a robust backend, ensuring a seamless and organized task management experience. From stunning UI to real-time synchronization, this app has you covered.

## Screenshots

<img src="demo.png">

## Features

- **Stunning UI**: Immerse yourself in a visually captivating user interface designed to enhance your task management experience.

- **Optimized Backend**: The app's backend is finely tuned for optimal performance, ensuring smooth navigation and operation.

- **Offline Access**: With Sqflite integration, the app remains fully functional even when offline, so you can manage tasks without interruptions.

- **Real-time Sync**: The Firebase Realtime Database powers real-time synchronization of tasks across multiple devices, making sure your tasks are up-to-date everywhere.

- **Multi-Device Experience**: Create, update, or delete tasks on one device and see the changes instantly reflected on all devices linked to your account.

- **Secure Authentication**: Firebase Authentication ensures the security of your tasks and data, allowing you to manage your to-dos with peace of mind.

- **Authentication and Session Management**: Utilizing Firebase Authentication and the `firebase_auth` package, the app provides a robust user authentication system. The session management is handled seamlessly, allowing users to securely access their tasks.

## Installation

1. Clone this repository using `git clone https://github.com/Hamad-Anwar/Task-Sync-Pro-Flutter.git
2. Navigate to the project directory: `cd task-scheduler-app`
3. Install dependencies: `flutter pub get`
4. **Add `google-services.json`:** For Firebase setup, each developer needs to add their own `google-services.json` file obtained from their Firebase project. Place this file in the `android/app` directory.

5. **Set Up Firebase Authentication:**
   - Go to the Firebase Console and create a project.
   - Enable the Email/Password sign-in method.
   - Add your Android app to the project and download the `google-services.json` file.
   - Add your iOS app if needed and download the `GoogleService-Info.plist` file.

6. **Set Up Firebase Realtime Database:**
   - In the Firebase Console, create a Realtime Database.
   - Set up security rules as per your requirements.
   - Update the Firebase configuration in your Flutter app code.

7. Run the app: `flutter run`

## Dependencies

This app utilizes the following dependencies:

- **google_fonts: ^5.1.0**: Provides easy access to a wide range of Google Fonts for consistent and appealing typography in the app.

- **get: ^4.6.5**: Offers a clean and reactive state management solution for your Flutter app, simplifying UI updates and interactions.

- **email_validator: ^2.1.17**: Allows you to validate email addresses, ensuring accurate input during user registration and login.

- **font_awesome_flutter: ^10.5.0**: Grants access to a comprehensive library of FontAwesome icons to enhance the visual elements of your app.

- **firebase_core: ^2.15.1**: Essential for initializing and connecting your Flutter app with Firebase services.

- **firebase_auth: ^4.7.3**: Enables robust user authentication using various methods, enhancing app security.

- **firebase_database: ^10.2.5**: Provides integration with the Firebase Realtime Database for real-time synchronization of tasks.

- **shared_preferences: ^2.2.0**: Allows you to store simple key-value pairs on the device, facilitating data persistence.

- **google_sign_in: ^6.1.4**: Streamlines the integration of Google Sign-In functionality for user authentication.

- **sign_in_with_apple: ^5.0.0**: Simplifies the process of adding Apple Sign-In as an authentication option in your app.

- **flutter_svg: ^2.0.7**: Renders SVG images, offering a scalable and resolution-independent solution for graphics.

- **intl: ^0.18.1**: Provides internationalization and localization support, making your app accessible to users from different regions.

- **sqflite: ^2.3.0**: Offers local database capabilities, enabling offline access and data storage even when the app is not connected to the internet.

- **connectivity: ^3.0.6**: Monitors network connectivity, allowing you to adapt your app's behavior based on the user's internet status.

## Contributions

Contributions are welcome! If you find a bug or want to add new features, feel free to open an issue or submit a pull request. Please follow our [contribution guidelines](/CONTRIBUTING.md).

## License

This project is licensed under the [MIT License](/LICENSE).

---

### Designed and developed with ❤️ by [Hamad Anwar](https://www.linkedin.com/in/hamad-anwar/).
