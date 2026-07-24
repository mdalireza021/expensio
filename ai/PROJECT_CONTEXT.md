# Project Context: Expensio

Expensio is a premium, enterprise-grade personal finance and expense tracking application designed for Android and iOS. It delivers a visually stunning, premium user experience following Material 3 guidelines and operates on a robust offline-first architecture.

---

## 🎯 Business Objective
Provide users with a secure, offline-first ledger to track expenses, establish monthly budgets, and analyze spending patterns. Business requirements demand absolute data integrity, quick responsive transitions, clear data backup/restore pathways, user session protection, and real-time push notification reminders.

---

## 💻 Tech Stack
- **Framework**: Flutter (latest stable)
- **State Management**: Riverpod (v2.6+, utilizing Riverpod annotations & generator)
- **Routing**: GoRouter (v14+)
- **Local Database**: Sqflite (SQLite helper with cascade actions, indices, and transactions)
- **Authentication**: Firebase Authentication (Email & Password, Session Persistence)
- **Design System**: Material 3 (with custom light/dark theme models)
- **Local Cache & Settings**: SharedPreferences
- **Primary Currency**: Bangladeshi Taka (৳ / BDT)

---

## 🔄 Offline-First & Future Sync Strategy
1. **Offline-First Storage**: All ledger entries, profile cached details, category customization, and budgets are written directly to the local SQLite database.
2. **Firebase Auth Integration**: User identity is managed in the cloud. Upon sign-in, profile metadata caches are bound to the user's unique Firebase UID (`TEXT PRIMARY KEY` in SQLite `profile` table version 4).
3. **Future Cloud Sync Strategy**: 
   - A background sync engine will reconcile local Sqflite change-logs with a PostgreSQL backend database via a REST API using the user's Firebase UID.
   - Attachments and receipts will be backed up directly to Firebase Cloud Storage.

---

## 📁 Repository Structure
The project strictly implements modular **Clean Architecture** slices inside the `features` folder, alongside a global `core` folder for shared utilities:

```
lib/
├── main.dart                          # App initialization, Firebase & global dependency bootstrap
├── core/                              # Shared framework configurations & utilities
│   ├── constants/                     # Color palettes, asset paths, typography styles
│   ├── database/                      # Sqflite helper (schema definitions, seed data, indices)
│   ├── errors/                        # Custom Failure definitions (Auth, Database, Cache)
│   ├── routes/                        # GoRouter declarative configuration and guards
│   ├── services/                      # Global services (AppNotificationService, NotificationService)
│   ├── theme/                         # Material 3 light/dark style configurations
│   ├── utils/                         # Result pattern definitions (Success, FailureResult)
│   └── widgets/                       # Reusable UI widgets (LoadingDialog, PrimaryButton, etc.)
└── features/                          # Sliced Clean Architecture feature modules
    ├── auth/                          # Firebase sign-in, Splash routing, Session persistence
    ├── backup/                        # Local DB JSON export, directory picker fallback, progress
    ├── budget/                        # Monthly spending limits and alerts
    ├── category/                      # Category CRUD grid and icon picker
    ├── dashboard/                     # Financial ledger overview cards and chart segments
    ├── expense/                       # Expense CRUD, receipt attachments, list searches
    ├── notification/                  # Offline history logs, permissions flow, token caching, Center UI
    ├── settings/                      # Preferences, theme toggles, user profile details
    └── statistics/                    # Donuts & trend charts for spending patterns
```

---

## 🚀 Key Implemented Features
- **Firebase Auth**: Session monitoring on startup, remember-me email caching, custom styled login form.
- **Dynamic User Profiles**: Profile data caching linked to Firebase UIDs; read-only email display; profile picture cropping & local storage.
- **Enterprise Notification System**: Rounded floating top-banner raw-snackbar overlays (`AppNotificationService`) with left accent strips, status-specific vector icons, and swipe-dismiss.
- **Loading Overlay**: A premium blur overlay (`LoadingDialog`) featuring dynamic status text updates with slide-fade animation.
- **Local DB Backup & Restore**:
  - **Backup**: Indented JSON compilation of the database (`profile`, `expenses`, `categories`, `budgets`, `payment_methods`) and settings exported to a file, prompting the user with a directory picker when local storage directories are restricted.
  - **Restore**: Parses and validates backup JSON files (checking app, DB, backup versions and verifying matching user UIDs). Provides **Merge Mode** (keeps existing records, skips duplicates, loads missing items) and **Replace Mode** (clears all databases and imports backup entries) running inside a secure single SQLite transaction with auto-rollback on failure.
- **FCM & Local Push Notifications**: 
  - **App State Handlers**: Processes push notifications in foreground, background, and terminated states.
  - **Notification Channels**: Distinct Android channels configured for High Priority, Default, Reminders, Promotions, Expenses, and Backups.
  - **Local History Logger**: Auto-logs all received notifications in an offline SQLite schema (`notifications` table version 5).
  - **Notification Center Screen**: Provides search, type filters (Reminders, Expenses, Backups), unread counts badge, swipe-to-delete, and mark-all-read.

---

## 🛠️ Dependency Summary (`pubspec.yaml`)
- `flutter_riverpod` & `riverpod_annotation`: State management and Dependency Injection.
- `go_router`: Declarative routing with guards.
- `sqflite` & `path`: Local SQLite database operations.
- `firebase_core`, `firebase_auth`, & `firebase_messaging`: User identity and cloud messaging.
- `flutter_local_notifications`: Foreground custom popups and channels.
- `permission_handler`: Android 13+ runtime permissions.
- `device_info_plus`: SDK version target detection.
- `file_picker`: File system export directory targeting.
- `intl`: DateTime manipulation, currency formatting.
- `image_picker` & `image_cropper`: Profile avatar processing.
- `fl_chart`: Render statistics donut/trend diagrams.
