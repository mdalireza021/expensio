# Feature Tracker: Expensio

This tracker maintains project features, implementation status, and assignments. Every task must be documented using the template below to ensure consistency.

---

## 📋 Feature Tracker Template

```markdown
### [Feature Name]
- **Priority**: HIGH | MEDIUM | LOW
- **Status**: NOT_STARTED | IN_PROGRESS | BLOCKED | COMPLETED | CANCELLED
- **Assigned Agent / AI**: [Agent Name / None]
- **Started Date**: YYYY-MM-DD
- **Completed Date**: YYYY-MM-DD
- **Dependencies**: [Feature Names / None]
- **Completed Tasks**:
  - [x] Task 1
- **Remaining Tasks**:
  - [ ] Task 2
- **Notes**: [Important context details]
```

---

## ⚡ Implemented Features

### Firebase Authentication Integration
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-23
- **Completed Date**: 2026-07-23
- **Dependencies**: None
- **Completed Tasks**:
  - [x] Add `firebase_core` and `firebase_auth` dependencies.
  - [x] Build remote datasource, repository models, and use cases.
  - [x] Build `AuthController` and permanent dependency injection binding.
  - [x] Implement pulsing logo brand loader in `SplashPage`.
  - [x] Implement validated forms, Remember Me caching, and password toggles on `LoginPage`.
- **Remaining Tasks**: None
- **Notes**: Session status redirects authenticated users to the dashboard and unauthenticated users to `/login`.

### User Profile Database & Type Migration
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-23
- **Completed Date**: 2026-07-23
- **Dependencies**: Firebase Authentication Integration
- **Completed Tasks**:
  - [x] Upgrade SQLite Database helper schema to version 4.
  - [x] Migrate profile table `id` primary key type to `TEXT` (accepts Firebase UID).
  - [x] Relate profile queries and storage calls to user's UID.
  - [x] Configure Profile screen inputs to display email address as read-only.
  - [x] Wire dashboard welcome banner to read profile name dynamically.
- **Remaining Tasks**: None
- **Notes**: All SQLite profile records are indexed by Firebase UIDs.

### Reusable Enterprise Notification System
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-23
- **Completed Date**: 2026-07-23
- **Dependencies**: None
- **Completed Tasks**:
  - [x] Create `AppNotificationService` implementing snackbar overlays.
  - [x] Configure rounded sheets, left accent borders, status icons, and swipe-dismiss actions.
- **Remaining Tasks**: None
- **Notes**: Completely replaces default snackbars with premium responsive overlays.

### Reusable Loading Progress Dialog
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-23
- **Completed Date**: 2026-07-23
- **Dependencies**: None
- **Completed Tasks**:
  - [x] Create `LoadingDialog` implementing `BackdropFilter` overlays.
  - [x] Support `ValueNotifier<String>` text changes inside the blur panel.
  - [x] Add dynamic text switching using slide-fade animations.
- **Remaining Tasks**: None
- **Notes**: Accessible dynamically via helper classes.

### Local JSON Backup & Restore Module
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-23
- **Completed Date**: 2026-07-23
- **Dependencies**: User Profile Database & Type Migration
- **Completed Tasks**:
  - [x] Define `BackupRepository` and use cases.
  - [x] Build `LocalBackupRepository` serializing Sqflite tables and settings to JSON.
  - [x] Build `BackupController` handling delay simulation and file exports.
  - [x] Implement fallback `file_picker` picker when Downloads directories are restricted.
  - [x] Design settings-linked `BackupPage` showing checklists and instructions.
- **Remaining Tasks**: None
- **Notes**: Serializes tables: profile, expenses, categories, budgets, and payment methods.

### Android Gradle Configuration for Firebase
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-24
- **Completed Date**: 2026-07-24
- **Dependencies**: Firebase Authentication Integration
- **Completed Tasks**:
  - [x] Register `com.google.gms.google-services` plugin version `4.4.2` in `settings.gradle.kts`.
  - [x] Apply the plugin inside `app/build.gradle.kts`.
  - [x] Confirm `namespace` and `applicationId` match package reference `com.expensio.expensio`.
- **Remaining Tasks**: None
- **Notes**: Solves runtime/compile errors caused by unparsed `google-services.json` credentials.

### Local JSON Restore Feature
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-24
- **Completed Date**: 2026-07-24
- **Dependencies**: Local JSON Backup & Restore Module, Firebase Authentication Integration
- **Completed Tasks**:
  - [x] Extend `BackupRepository` interface to add restore methods.
  - [x] Implement select, read, validate, restoreDatabase, and restoreSettings in `LocalBackupRepository`.
  - [x] Create the 8 restore use cases (`SelectBackupFileUseCase`, `ReadBackupUseCase`, `ValidateBackupUseCase`, `RestoreDatabaseUseCase`, `RestoreProfileUseCase`, `RestoreExpensesUseCase`, `RestoreCategoriesUseCase`, `RestoreSettingsUseCase`).
  - [x] Implement picker, schema validations, user UID matches, metadata checks, transaction logic, and GetX controller reloading in `BackupController`.
  - [x] Design premium `RestorePage` UI with detail rows, Grid stats summary, and radio selection for Merge vs Replace modes.
  - [x] Add `/restore` route in `app_routes.dart` and add "Restore Data" tile trigger inside `settings_page.dart`.
- **Remaining Tasks**: None
- **Notes**: Uses SQLite transaction rolls-back automatically if inserts fail to preserve schema constraint integrity.

### Push Notification Module
- **Priority**: HIGH
- **Status**: COMPLETED
- **Assigned Agent / AI**: Antigravity
- **Started Date**: 2026-07-24
- **Completed Date**: 2026-07-24
- **Dependencies**: Firebase Authentication Integration
- **Completed Tasks**:
  - [x] Install `firebase_messaging`, `flutter_local_notifications`, `permission_handler`, and `device_info_plus` dependencies.
  - [x] Update database schema version to `5`, add `notifications` database table, and configure migrations.
  - [x] Create notifications domain layer (`NotificationItem` entity, repository interface, and five core use cases).
  - [x] Create notifications data layer (`NotificationModel` mapping, `NotificationLocalDataSource` SQLite store, and repository implementation).
  - [x] Define Riverpod DI providers and build `NotificationController` extending `AsyncNotifier` to handle history lists, unread counters, and custom query filters.
  - [x] Design premium `NotificationItemTile` and `NotificationCenterPage` UI.
  - [x] Implement robust foreground/background/terminated state handlers inside `NotificationService` and custom local channels.
  - [x] Configure payload-based routes inside `NotificationRouter` mapped to GoRouter pages.
  - [x] Write robust unit test cases checking serialization maps, token caching, controller states, filters, and read flags.
- **Remaining Tasks**: None
- **Notes**: FCM Registration tokens are saved to local cache via `SharedPreferences`. All logs are persisted offline.
