# AI Handoff Record: Expensio

This record serves as the single source of truth for the current state of the repository, completed changes, and next development steps.

---

## 📌 Handoff Details
- **Current Branch**: `main`
- **Current Version**: `1.4.0`
- **Current Phase**: Clean Architecture Refactoring & Framework Decoupling
- **Handoff Date**: 2026-07-24

---

## 🚀 Completed Work
1. **Settings and Backup Framework Decoupling**: Refactored `ProfileRepositoryImpl` and `LocalBackupRepository` to inject the domain boundary `AuthRepository` rather than import `FirebaseAuth` directly. Resolves cross-feature architectural coupling.
2. **Pure Routing guards**: Replaced the native `User` object stream in GoRouter redirects checks with a stream of the pure `AppUser` domain entity (`appAuthStateProvider`). The navigation configuration is now 100% framework-independent.
3. **Async Context Safety**: Resolved all linter warnings in `backup_controller.dart` where `BuildContext` was accessed across async gaps by inserting `context.mounted` status checks.
4. **Push Notification Module**: Integrated Firebase Cloud Messaging (FCM) to handle push notifications across Foreground, Background, and Terminated states.
5. **SQLite History Logs**: Upgraded database helper to schema version 5, adding the offline `notifications` table containing history logs.
6. **Local Notification Popups**: Configured `flutter_local_notifications` popups and created distinct Android notification channels.
7. **Notification Router**: Implemented payload-based deep-linking to route users to transaction details, backups, profile, or settings screens from taps.
8. **Notification Center UI**: Designed a premium notifications history feeds dashboard with search filters, ChoiceChips, swipe-to-delete, and mark-all-read buttons.
9. **Notification Unit Tests**: Added verification suites checking serialization maps, token caching, controller states, filters, and read flags.
10. **Riverpod State Management Migration**: Refactored the entire project from GetX to Riverpod. Replaced all reactive (`GetX`/`Rx`/`Obx`) controller logic with clean `Notifier` and `AsyncNotifier` components generated via `riverpod_generator`.
11. **GoRouter Routing Migration**: Swapped GetX routing for declarative `GoRouter` paths, supporting auth-state observers and programmatic redirect workflows.
12. **Firebase Authentication Integration**: Email/Password authentication, credentials persistence (Remember Me), and session-observer splash screen routing.
13. **User Profile Migration**: Database helper upgraded to version 4; profile table primary key refactored to `TEXT` (Firebase UID); profile email set to read-only; dashboard header welcome text reads profile name dynamically.
14. **AppNotificationService**: Centralized custom raw-snackbar service replacing all direct references to `Get.snackbar`.
15. **LoadingDialog**: Blur overlay progress card with dynamic text updates and slide-fade transitions.
16. **Local Backup & Restore Modules**:
    - **Backup**: JSON database compiler and settings export; File Picker folder selector fallback.
    - **Restore**: Implemented file picker path select, JSON loading, schema version validations, user UID matching, and transactional database/settings restore use cases. Created the Material 3 `RestorePage` UI and mapped Settings page triggers.

---

## 📋 Technical Debt & Code Cleanup
- **Linter Warnings**: Resolved previous async context linter warnings. The project's custom notification, backup, settings, and auth code packages are fully warnings-free.

---

## 🔍 Known Issues
- None. Static analysis (`flutter analyze`) compiles cleanly and all unit/widget tests pass successfully.

---

## 🏁 Next Development Priorities (Version 1.5.0)
1. **Custom Category Grid Picker**: Implement an interactive widget on the category list page letting users configure new categories with custom colors and Material icons.
2. **Custom Payment Method Manager**: Implement creation dialogs for bank accounts, debit/credit cards, and mobile wallets.
3. **Budget Proximity Notifications**: Add threshold indicators that trigger warning banners when monthly spending reaches 80% and 100% of the active budget limit.
