# Expensio - Enterprise Expense Tracker

Expensio is a premium, enterprise-grade personal finance application built with Flutter, following **Enterprise Clean Architecture** guidelines and Material 3 design systems. The app operates offline using Sqflite for local storage and SharedPreferences for application settings, with state management, dependency injection, and routing orchestrated by GetX.

---

## 🏗️ Clean Architecture

The project strictly separates core logical responsibilities into layers:

```
Presentation Layer (UI, Bindings, Controllers)
       ↓
Domain Layer (Entities, Use Cases, Repository Contracts)
       ↓
Data Layer (Models, Repositories Implementation, Local Datasources)
       ↓
Local Storage (Sqflite SQLite Database, SharedPreferences)
```

1. **Domain Layer**: The core of the application. It contains pure Dart entities (`Expense`, `Category`, `PaymentMethod`) that have zero serialization annotations (no JSON/Map conversion) to ensure they are decoupled from database structures. Use cases orchestrate business logic.
2. **Data Layer**: Responsible for mapping databases/endpoints to domain structures. Models (`ExpenseModel`, `CategoryModel`, `PaymentMethodModel`) inherit from entities and implement serialization methods (`toMap`, `fromMap`, `fromJoinMap`). Repository implementations coordinate data flows, wrapping exceptions using the `Result` pattern to prevent crashes in the UI.
3. **Presentation Layer**: Built with GetX. Controllers maintain reactive state machines (loading, success, empty, error), bindings manage lazy-loaded dependency injection (DI), and pages present the custom styled Material 3 widgets.

---

## 📁 Directory Structure

```
lib/
├── main.dart                      # App entrypoint (initializes SharedPreferences & DB)
├── core/                          # Shared configurations, helpers and app shell components
│   ├── constants/                 # Hex colors, static strings and styles
│   ├── database/                  # SQLite helper (table definitions, seeding, indices, migrations)
│   ├── errors/                    # Base Failure classes (Database, Validation, Cache)
│   ├── routes/                    # GetX centralized routes dictionary and pages list
│   ├── theme/                     # Material 3 light/dark style definitions
│   ├── utils/                     # Result pattern unions (Success, FailureResult)
│   └── widgets/                   # Reusable UI widgets (primary button, search field, state overlays)
└── features/                      # Modular features slices
    ├── dashboard/                 # Overview dashboard showing totals, budget, quick actions
    ├── category/                  # Category CRUD management grid and selectors
    ├── expense/                   # Expense management (details, forms, filters, search, duplicates)
    ├── statistics/                # Spend analytics charts (donut chart, weekly trend bar chart)
    └── settings/                  # App preferences (dark mode, currency symbol, default fallbacks)
```

---

## 🗄️ Database Schema & Seeding

Expensio uses SQLite via `sqflite` with foreign key constraints enabled.

### Database Schema Relational Map

- **`categories`**: Tracks spending categories (ID, name, Material icon code point, color, system flag).
- **`payment_methods`**: Tracks payment modes (ID, name, icon code, color, system flag).
- **`expenses`**: Tracks ledger entries, holding foreign keys to `categories(id)` and `payment_methods(id)` with cascade deletes on categories.

### Optimization & Transactions

- **Indexes**: Query performance is optimized via database indexes on search/dashboard columns (`idx_expenses_date`, `idx_expenses_category`, `idx_expenses_payment`).
- **Seeding**: Upon first database initialization, the database helper executes a single transaction pre-populating default categories (Food, transport, etc.) and payment methods (Cash, credit card, etc.).

---

## 💉 Dependency Injection & Routing

- **Centralized Routes**: Routing configurations are mapped inside [`app_routes.dart`](lib/core/routes/app_routes.dart).
- **Binding DI**: GetX `Bindings` handle lazy-loading controllers, repositories, and datasources.
- **Combined Bindings**: For pages that consume multiple controllers (like the dashboard and expense forms), multiple bindings are supplied to the `GetPage` registry, ensuring all dependencies are fetched just-in-time and disposed automatically on exit.

---

## 🔄 Future REST API Integration

The architecture is explicitly designed so that REST APIs can easily replace the local Sqflite repository in the future:

### Step 1: Create an API Datasource
Define a remote datasource in the data layer:
```dart
abstract class ExpenseRemoteDataSource {
  Future<List<ExpenseModel>> getExpenses();
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  final ApiClient client;
  ExpenseRemoteDataSourceImpl(this.client);
  
  @override
  Future<List<ExpenseModel>> getExpenses() async {
    final response = await client.get('/expenses');
    return (response.data as List).map((e) => ExpenseModel.fromJson(e)).toList();
  }
}
```

### Step 2: Swap the Repository Source
Modify `ExpenseRepositoryImpl` to consume the remote datasource instead of (or in addition to as a cache fallback) the local datasource:
```dart
class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseRemoteDataSource remoteDataSource;
  final ExpenseLocalDataSource localDataSource; // For caching

  ExpenseRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Result<List<Expense>, Failure>> getExpenses(...) async {
    try {
      final remoteExpenses = await remoteDataSource.getExpenses();
      // Sync local DB cache
      await localDataSource.saveExpenses(remoteExpenses);
      return Success(remoteExpenses);
    } catch (e) {
      // Fallback to local DB offline cache
      final localCached = await localDataSource.getExpenses();
      return Success(localCached);
    }
  }
}
```

### Step 3: Register in Bindings
Swap out the bindings in `ExpenseBinding` to feed the remote datasource to the repository:
```dart
Get.lazyPut<ExpenseRemoteDataSource>(() => ExpenseRemoteDataSourceImpl(Get.find()));
Get.lazyPut<ExpenseRepository>(() => ExpenseRepositoryImpl(
  remoteDataSource: Get.find(), 
  localDataSource: Get.find()
));
```
**Crucially, the Presentation layer (controllers and pages) and the Domain layer (usecases and entities) require zero code changes.** The UI remains completely decoupled.
