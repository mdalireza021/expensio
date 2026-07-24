# Changelog: Expensio

All notable changes to this project are documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) and adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.4.0] — 2026-07-24

### Changed
- **Architectural Decoupling**: Refactored settings, backup, and core routing modules to decouple them from direct dependencies on `firebase_auth`.
- **Pure Routing State**: Updated `GoRouter` path guards to observe `appAuthStateProvider` (exposing `AppUser` entity) instead of the native Firebase `User` stream.
- **Dependency Injection**: Refactored `ProfileRepositoryImpl` and `LocalBackupRepository` to inject `AuthRepository` (domain boundary contract) instead of referencing client libraries directly.
- **Asynchronous User Queries**: Updated profile and backup data adapters to query user identity fields asynchronously from the repository.
- **Settings & Backup Controller**: Decoupled presentation logic, replacing direct Firebase client queries with `GetCurrentUserUseCase`.

### Fixed
- **Context-Safety Warnings**: Added `if (context.mounted)` validations across async boundaries in `backup_controller.dart` to resolve all compiler linter warnings.
- **Transitive Dependency**: Added direct `collection` dependency in `pubspec.yaml` to ensure build environment stability.

---

## [1.3.0] — 2026-07-24

### Added
- **Push Notification Module**: Integrated Firebase Cloud Messaging (FCM) to handle push notifications across Foreground, Background, and Terminated states.
- **SQLite History Logs**: Created `notifications` table (schema version 5) mapping logged messages offline with search and filter indexes.
- **Local Notification Popups**: Configured `flutter_local_notifications` popup alerts and created dedicated Android notification channels (High Priority, Default, Reminders, Promotions, Expenses, Backups).
- **Notification Router**: Implemented payload-based deep-linking to route users to transaction details, backups, profile, or settings screens from taps.
- **Notification Center UI**: Designed a premium notifications history feeds dashboard with search filters, ChoiceChips, swipe-to-delete, and mark-all-read buttons.
- **Notification Unit Tests**: Added verification suites checking serialization maps, token caching, controller states, filters, and read flags.

---

## [1.2.0] — 2026-07-24

### Changed
- **Architectural Migration**: Refactored the entire application to replace GetX with Riverpod for state management.
- **Provider System**: Created global dependency injection providers using Riverpod Annotations and `build_runner` code generation.
- **GoRouter Integration**: Replaced GetX navigation routing with declarative GoRouter routing and built auth-based auto-redirection.
- **Removed GetX Binding Modules**: Deleted all unused binding files, streamlining the presentation setup.
- **Codebase Cleanliness**: Addressed and resolved all static analysis lints and warnings to maintain a pristine warning-free status.

### Fixed
- **Testing suite**: Rewrote `ProfileController` unit tests to run within Riverpod `ProviderContainer` scopes.

---

## [1.1.0] — 2026-07-24

### Added
- **Firebase Authentication**: Integrated email/password sign-in remote data adapters and observer patterns.
- **Remember Me Logic**: Added preference caching inside `SharedPreferences` to remember user login credentials.
- **Splash Router**: Added brand animation page that checks active Firebase session details on startup.
- **AppNotificationService**: Created custom floating banner raw-snackbars with colored indicator bars, icons, and swipe-dismiss actions.
- **LoadingDialog**: Created BackdropFilter overlay panel with slide-fade status text updates.
- **JSON Backup Engine**: Created local JSON database compiler and export pages.
- **Restore Engine**: Created transaction-based SQLite parser and importer supporting both Merge and Replace modes with automatic transaction rollback.
- **Restore Page**: Added premium Material 3 backup details information cards, stats summary grid, and radio selection controls.
- **Restore Use Cases**: Implemented 8 modular restore usecases mapping repo operations.
- **Directory Picker**: Integrated `file_picker` fallback selection when OS storage directories are restricted.

### Changed
- **Database Schema (Version 4)**: Upgraded profile table to utilize text-based primary key mapping to Firebase UIDs.
- **Profile Page**: Locked email entry to read-only state.
- **Dashboard Header**: Connected header text to read user profile name dynamically.

### Fixed
- **Android Gradle Builds**: Configured `settings.gradle.kts` and `app/build.gradle.kts` to correctly read `google-services.json` credentials.
- **GetX Lifecycles**: Resolved runtime controller exceptions by configuring `fenix: true` on Profile and Budget controllers.

---

## [1.0.0] — 2026-07-20

### Added
- **Core Framework**: Setup GetX state management, light/dark Material 3 themes, and central routing directories.
- **Sqflite Database**: Created SQLite database helper, seeded default payment methods, seeded default categories, and added performance indexes.
- **Expense CRUD**: Implemented ledger transaction list additions, update modifications, deletions, search filters, and detail screens.
- **Monthly Budgets**: Added limits controls and spending calculations.
- **Settings Screen**: Created preferences controllers (currencies, first-day-of-week, system theme toggles).
