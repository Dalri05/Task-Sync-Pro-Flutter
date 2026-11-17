# Task Sync Pro — Entrega N2 (Sprint 2)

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

## Sprint 3 — Estado de envio e aviso único ao reconectar

Planejamento, user story, critérios de aceite, MoSCoW, backlog e padrão Adapter: [docs/sprint3.md](docs/sprint3.md).

* Cada tarefa mostra se está **guardada no aparelho**, **aguardando envio** ou **enviada** (`TaskSyncState`, `TaskSyncChip`).
* Ao voltar a internet, **um único aviso** informa quantas tarefas foram enviadas e quantas ainda aguardam (`ReconnectTracker`, `ReconnectNotice`); oscilações de rede e reenvios automáticos não geram aviso.
* O indicador de sincronização (`SyncStatusBadge`) agora aparece na home.
* Padrão **Adapter** para a conectividade: `lib/data/network/connectivity_monitor.dart`.
* Novos testes: `task_sync_state_test.dart`, `reconnect_notice_test.dart`, `connectivity_monitor_test.dart` (152 testes no total).

## Como rodar os testes

Pré-requisitos: Flutter 3.38.4 (stable). Os testes do banco local usam `sqflite_common_ffi`, que precisa da `libsqlite3` do sistema (no macOS já vem instalada; no Linux: `sudo apt-get install libsqlite3-dev`).

```bash
flutter pub get
flutter test                                   # todos os testes (152)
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
