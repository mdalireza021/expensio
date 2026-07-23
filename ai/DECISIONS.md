# Architectural Decision Records (ADR): Expensio

This document catalogs key design and architectural decisions made throughout the project lifecycle.

---

## 🔖 ADR 1: State Management & Routing via GetX
- **Decision Date**: 2026-07-20
- **Status**: APPROVED
- **Context**: The application requires responsive routing, dynamic state reactive updates, and dependency injection without verbose boilerplate.
- **Alternatives Considered**: Provider, Bloc, Riverpod.
- **Reasoning**: GetX combines state management (observables), simplified routing maps, and a runtime dependency injection container (lazy loading, persistent, fenix parameters) in a single package. This accelerates developer productivity and maintains clean bindings templates.
- **Impact**: Codebase depends heavily on GetX. Views must use `GetView` and state variables must be declared as `Rx` observables (e.g. `.obs`).

---

## 🔖 ADR 2: Sqflite as Primary Storage (Local-First Strategy)
- **Decision Date**: 2026-07-20
- **Status**: APPROVED
- **Context**: Users expect the ledger to function without delay, even offline.
- **Alternatives Considered**: Hive, Shared Preferences (for complete databases), Cloud Firestore direct queries.
- **Reasoning**: SQLite provides relational structure, cascade constraints, indexed queries, and supports complex queries. It is ideal for transactional financial ledgers.
- **Impact**: All data is written locally first. Repository wrappers must coordinate SQLite operations inside transactions.

---

## 🔖 ADR 3: Firebase Authentication for Cloud Identity
- **Decision Date**: 2026-07-22
- **Status**: APPROVED
- **Context**: The app needs secure authentication with user session persistence.
- **Alternatives Considered**: Custom REST API endpoints, Supabase Auth.
- **Reasoning**: Firebase Auth is a mature service providing email/password authentication, automatic session caching, and security checks on startup.
- **Impact**: Firebase dependencies are added. Internet access is required during registration/login. Once authenticated, user tokens are handled automatically.

---

## 🔖 ADR 4: SQLite Schema Upgrade (Version 4 UID Mapping)
- **Decision Date**: 2026-07-23
- **Status**: APPROVED
- **Context**: In version 3 and below, the `profile` SQLite table used an autoincrement integer primary key (`id: 1`). This was incompatible with Firebase Authentication, where profiles must be tied directly to active Firebase users.
- **Alternatives Considered**: Keep integer keys and add a `firebase_uid` column.
- **Reasoning**: Replacing the integer primary key with `TEXT PRIMARY KEY` mapping directly to the active Firebase UID is simpler and prevents orphaned profile rows.
- **Impact**: The database version is upgraded to `4`. Old tables are dropped and recreated. SQLite CRUD transactions must extract and supply the current Firebase UID context.

---

## 🔖 ADR 5: Custom Notification Service (`AppNotificationService`)
- **Decision Date**: 2026-07-23
- **Status**: APPROVED
- **Context**: Standard browser alerts and default `Get.snackbar` overlays lack premium design options, custom animation hooks, rounded corners, and left accent strips.
- **Alternatives Considered**: Default Flutter `SnackBar`, standard `Get.snackbar`.
- **Reasoning**: Creating a centralized `AppNotificationService` wrapping `Get.rawSnackbar` allows us to enforce high-end Material 3 aesthetics (rounded top cards, swipe-dismiss, warning left accents) across all screens.
- **Impact**: All direct calls to `Get.snackbar` are deprecated and replaced.

---

## 🔖 ADR 6: Directory Picker Backup Fallback
- **Decision Date**: 2026-07-23
- **Status**: APPROVED
- **Context**: Operating system sandboxing on modern Android and iOS devices blocks direct file writes to public download directories.
- **Alternatives Considered**: Throw storage errors, crash application, write only to local caches.
- **Reasoning**: When the application fails to access default directories, we use `file_picker` to display a directory selector modal, letting the user choose their own destination directory.
- **Impact**: Prevents permission failure crashes and gives the user control over backup file destinations.
