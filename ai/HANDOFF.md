# AI Handoff Record: Expensio

This record serves as the single source of truth for the current state of the repository, completed changes, and next development steps.

---

## 📌 Handoff Details
- **Current Branch**: `main`
- **Current Version**: `1.3.0`
- **Current Phase**: Push Notification Module Integration
- **Handoff Date**: 2026-07-24

---

## 🚀 Completed Work
1. **Push Notification Module**: Integrated Firebase Cloud Messaging (FCM) to handle push notifications across Foreground, Background, and Terminated states.
2. **SQLite History Logs**: Upgraded database helper to schema version 5, adding the offline `notifications` table containing history logs.
3. **Local Notification Popups**: Configured `flutter_local_notifications` popups and created distinct Android notification channels (High Priority, Default, Reminders, Promotions, Expenses, Backups).
4. **Notification Router**: Implemented payload-based deep-linking to route users to transaction details, backups, profile, or settings screens from taps.
5. **Notification Center UI**: Designed a premium notifications history feeds dashboard with search filters, ChoiceChips, swipe-to-delete, and mark-all-read buttons.
6. **Notification Unit Tests**: Added verification suites checking serialization maps, token caching, controller states, filters, and read flags.
7. **Riverpod State Management Migration**: Refactored the entire project from GetX to Riverpod. Replaced all reactive (`GetX`/`Rx`/`Obx`) controller logic with clean `Notifier` and `AsyncNotifier` components generated via `riverpod_generator`.
8. **GoRouter Routing Migration**: Swapped GetX routing for declarative `GoRouter` paths, supporting auth-state observers and programmatic redirect workflows.
9. **Firebase Authentication Integration**: Email/Password authentication, credentials persistence (Remember Me), and session-observer splash screen routing.
10. **User Profile Migration**: Database helper upgraded to version 4; profile table primary key refactored to `TEXT` (Firebase UID); profile email set to read-only; dashboard header welcome text reads profile name dynamically.
11. **AppNotificationService**: Centralized custom raw-snackbar service replacing all direct references to `Get.snackbar`.
12. **LoadingDialog**: Blur overlay progress card with dynamic text updates and slide-fade transitions.
13. **Local Backup & Restore Modules**:
    - **Backup**: JSON database compiler and settings export; File Picker folder selector fallback.
    - **Restore**: Implemented file picker path select, JSON loading, schema version validations, user UID matching, and transactional database/settings restore use cases. Created the Material 3 `RestorePage` UI and mapped Settings page triggers.

---

## 📋 Technical Debt & Code Cleanup
- **`use_build_context_synchronously` warnings**: There are minor linter warnings in `backup_controller.dart` where `BuildContext` is accessed after async calls. In future cleanups, checking `mounted` states inside pages can resolve this cleanly.

---

## 🔍 Known Issues
- None. Static analysis (`flutter analyze`) compiles cleanly and all unit/widget tests pass successfully.

---

## 🏁 Next Development Priorities (Version 1.4.0)
1. **Custom Category Grid Picker**: Implement an interactive widget on the category list page letting users configure new categories with custom colors and Material icons.
2. **Custom Payment Method Manager**: Implement creation dialogs for bank accounts, debit/credit cards, and mobile wallets.
3. **Budget Proximity Notifications**: Add threshold indicators that trigger warning banners when monthly spending reaches 80% and 100% of the active budget limit.
