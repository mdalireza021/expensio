# AI Handoff Record: Expensio

This record serves as the single source of truth for the current state of the repository, completed changes, and next development steps.

---

## 📌 Handoff Details
- **Current Branch**: `main`
- **Current Version**: `1.2.0`
- **Current Phase**: Riverpod & GoRouter State Management Migration
- **Handoff Date**: 2026-07-24

---

## 🚀 Completed Work
1. **Riverpod State Management Migration**: Refactored the entire project from GetX to Riverpod. Replaced all reactive (`GetX`/`Rx`/`Obx`) controller logic with clean `Notifier` and `AsyncNotifier` components generated via `riverpod_generator`.
2. **GoRouter Routing Migration**: Swapped GetX routing for declarative `GoRouter` paths, supporting auth-state observers and programmatic redirect workflows.
3. **Old Codebase Cleanup**: Deleted all GetX `Binding` layers, decoupled dependencies, and streamlined model mapping.
4. **Firebase Authentication Integration**: Email/Password authentication, credentials persistence (Remember Me), and session-observer splash screen routing.
5. **User Profile Migration**: Database helper upgraded to version 4; profile table primary key refactored to `TEXT` (Firebase UID); profile email set to read-only; dashboard header welcome text reads profile name dynamically.
6. **AppNotificationService**: Centralized custom raw-snackbar service replacing all direct references to `Get.snackbar`.
7. **LoadingDialog**: Blur overlay progress card with dynamic text updates and slide-fade transitions.
8. **Local Backup Module**: JSON database compiler and settings export; File Picker folder selector fallback.
9. **Android Gradle Configuration**: Registered and applied the Google Services Gradle plugin inside `settings.gradle.kts` and `app/build.gradle.kts`.
10. **Knowledge System**: Created the `/ai` project documentation folder containing complete context, architecture, rules, roadmaps, and decision logs.
11. **Local Restore Module**: Implemented file picker path select, JSON loading, schema version validations, user UID matching, and transactional database/settings restore use cases. Created the Material 3 `RestorePage` UI and mapped Settings page triggers.

---

## 📋 Technical Debt & Code Cleanup
- **`use_build_context_synchronously` warnings**: There are minor linter warnings in `backup_controller.dart` where `BuildContext` is accessed after async calls. In future cleanups, passing `ref` or checking `mounted` states inside pages can resolve this cleanly.

---

## 🔍 Known Issues
- None. Static analysis (`flutter analyze`) compiles cleanly and all unit/widget tests pass successfully.

---

## 🏁 Next Development Priorities (Version 1.3.0)
1. **Custom Category Grid Picker**: Implement an interactive widget on the category list page letting users configure new categories with custom colors and Material icons.
2. **Custom Payment Method Manager**: Implement creation dialogs for bank accounts, debit/credit cards, and mobile wallets.
3. **Budget Proximity Notifications**: Add threshold indicators that trigger warning banners when monthly spending reaches 80% and 100% of the active budget limit.
