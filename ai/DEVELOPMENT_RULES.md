# Development Rules & Coding Standards: Expensio

This document outlines mandatory development rules and standards. All developers and AI coding assistants must adhere to these rules when modifying the codebase.

---

## 🚫 Layer Boundaries & Business Logic
1. **No Logic in UI**: Presentation Widgets must contain *zero* business calculations, validation calculations, file writing, or database operations. UI pages are purely descriptive.
2. **Never Query DB Directly from UI**: Pages and widgets must never access `DatabaseHelper` or SQL entities. All storage queries must pass through Use Cases to Repositories.
3. **No Direct Firebase in UI**: Pages and controllers must never import `firebase_auth` or check session objects directly. Use `AuthController` and the domain use cases.
4. **Use Case Isolation**: Use cases must handle exactly one business operation and contain no reference to UI classes, controllers, or elements.

---

## 🏗️ Clean Coding Standards
- **Strong Typing**: Avoid dynamic variables (`dynamic` type) unless strictly required for JSON parsing mappings. Write complete method signatures with explicit parameter types.
- **Null Safety**: Treat null values with caution. Use optional types (`?`) and handle them cleanly using fallback values or validation checks.
- **SOLID Principles**: Keep classes focused on a single responsibility. Extend behaviors through interfaces rather than direct overrides.
- **DRY (Don't Repeat Yourself)**: Consolidate redundant widgets, calculators, and builders into shared utility folders (`core/utils` or `core/widgets`).

---

## 🎨 Premium UI & Material 3 Guidelines
- **Color Consistency**: Consume colors exclusively from the theme configurations (`Theme.of(context)`) or `AppColors`. Never hardcode raw hex colors in ad-hoc widgets.
- **Aesthetic Elements**: Add border radius, drop shadows, subtle animation transitions, and backdrop blurs to match the premium dark/light design system.
- **Material 3 Icons**: Use standard rounded or outlined Material 3 icons. Avoid inconsistent icon systems.
- **Notification Warnings**: Trigger warning alerts and feedback exclusively via `AppNotificationService` static helpers (`showSuccess`, `showError`, etc.). Never call raw `Get.snackbar` or browser alerts.

---

## 📁 Naming & Folder Conventions
- **Naming System**:
  - Files: snake_case (e.g., `local_backup_repository.dart`).
  - Classes: PascalCase (e.g., `LocalBackupRepository`).
  - Methods & variables: camelCase (e.g., `generateBackupJson`).
- **Feature Slices**: When adding a new feature, place it within the `features/` directory following the Clean Architecture pattern:
  ```
  features/<feature_name>/
  ├── domain/
  │   ├── entities/
  │   ├── repositories/
  │   └── usecases/
  ├── data/
  │   ├── datasource/
  │   ├── models/
  │   └── repositories/
  └── presentation/
      ├── bindings/
      ├── controllers/
      ├── pages/
      └── widgets/
  ```

---

## 💾 Verification & Analysis Checklists
Before submitting code changes, verify:
1. **Compilation**: Run static analysis (`dart analyze`) and check for warnings or errors. Resolve deprecations and unused imports immediately.
2. **Unit Tests**: Run `flutter test` to verify that mock repository wrappers, controllers, and models remain correct. Update unit tests whenever models or domain entities change.
3. **Formatting**: Ensure your file formatting matches the standard Dart style guide (`dart format .`).
