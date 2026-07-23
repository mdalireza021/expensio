# System Architecture: Expensio

Expensio uses **Enterprise Clean Architecture** coupled with **GetX** state management. The architecture is decoupled to guarantee testability, maintainability, and compatibility with future API sync integrations.

---

## 🏗️ Architectural Layers

```
                               ┌─────────────────────────┐
                               │   Presentation Layer    │
                               │  (Pages, Controllers)   │
                               └────────────┬────────────┘
                                            │ Calls
                                            ▼
                               ┌─────────────────────────┐
                               │      Domain Layer       │
                               │  (Use Cases, Entities)  │
                               └────────────┬────────────┘
                                            │ Implements Contracts
                                            ▼
                               ┌─────────────────────────┐
                               │       Data Layer        │
                               │ (Models, Repos, Source) │
                               └─────────────────────────┘
```

### 1. Presentation Layer (UI & State)
- **Pages / Views**: Pure Material 3 stateless/stateful widgets. They must contain *zero* business logic.
- **Controllers**: Extends GetX `GetxController`. Manages state variables (Rx types), handles user inputs, calls use cases, and triggers success/error notifications.
- **Bindings**: Extends GetX `Bindings`. Declares and injects controllers, use cases, and repositories required for a route just-in-time, using `fenix: true` to support recreation.

### 2. Domain Layer (Pure Business Logic)
- **Entities**: Simple, immutable Dart models representing core data structures. They are independent of external packages, databases, and network adapters.
- **Use Cases**: Single-responsibility classes that define a specific task (e.g., `SaveBackupFileUseCase`). They are callable (using the `call` signature) and act as the sole bridge between controllers and repositories.
- **Repository Contracts**: Abstract interfaces outlining data operations.

### 3. Data Layer (Infrastructure & Adapters)
- **Models**: Extends domain entities, implementing serialization methods (`toMap`, `fromMap`, `fromJson`).
- **Repository Implementations**: Fulfills domain repository contracts, directing calls to local database sources or network APIs. Mapped failures are wrapped using the `Result` pattern.
- **Datasources**: Direct connections to external frameworks:
  - **Local Datasources**: CRUD operations targeting Sqflite or SharedPreferences.
  - **Remote Datasources**: Direct queries to Firebase Auth or REST endpoints.

---

## 🔄 Data Flow Example (Dashboard Greeting)

```
[DashboardPage] ────► [Obx widget] ────► [ProfileController.profile]
       │
       ▼ (Loads Profile)
[GetProfileUseCase.call()] ────► [ProfileRepositoryImpl.getProfile()]
                                              │
                                              ▼ (Finds Active Firebase UID)
                                 [ProfileLocalDataSource.getProfile(uid)]
                                              │
                                              ▼ (Queries)
                                        [SQLite Database]
```

---

## 💉 Dependency Injection & Lifetime Rules
Expensio orchestrates dependencies using GetX's dependency injection container:
- **`Get.lazyPut<T>(..., fenix: true)`**: Instantiates dependencies only when needed. The `fenix: true` parameter ensures that even if route changes dispose of a controller, the factory template is preserved to support recreation.
- **`Get.put(..., permanent: true)`**: Used for core controllers (like `AuthController` or `SettingsController`) that must stay active for the entire application life cycle.

---

## 🗄️ Database Schema & Versioning
Local storage uses SQLite via the `sqflite` package.
- **Helper**: `DatabaseHelper.instance` handles seeding default entries, managing constraints, and executing operations in database transactions.
- **Version 4 Migration**: Upgraded schema to support Firebase Auth. The `profile` table has `id TEXT PRIMARY KEY` mapping to the user's active Firebase UID. Old profile tables using autoincrement integers are dropped and migrated.
- **Indexes**: Query performance is optimized via database indexes on ledger columns:
  - `idx_expenses_date`
  - `idx_expenses_category`
  - `idx_expenses_payment`

---

## ❌ Error & Failure Architecture
To prevent UI crashes, raw database exceptions and Auth errors are never thrown up to the presentation controllers. Instead, the system uses the **Result** union pattern:

```dart
// Core abstraction returned by UseCases and Repositories
abstract class Failure {
  final String message;
  const Failure(this.message);
}

// Mapped instances
class DatabaseFailure extends Failure { ... }
class AuthFailure extends Failure { ... }
class CacheFailure extends Failure { ... }
```

Repositories wrap their calls inside a `Result<SuccessType, Failure>` wrapper:
```dart
Future<Result<Profile, Failure>> getProfile() async {
  try {
    final data = await localDataSource.getProfile(uid);
    return Success(data);
  } catch (e) {
    return FailureResult(DatabaseFailure(e.toString()));
  }
}
```

---

## 🌐 Future REST API Sync Migration
The architecture is designed to swap database bindings easily in the future:
1. **Create Remote Datasource**: Implement a remote datasource class performing REST requests (`http`/`dio`) using the user's Auth tokens.
2. **Reconcile Repository**: Modify the concrete repository implementations to fetch from the API, cache inside Sqflite, and return data to the domain layer.
3. **Presentation & Domain Safety**: Because the presentation controllers only interact with repository interfaces and abstract use cases, **zero changes are required in pages, widgets, or controllers** during the REST API migration.
