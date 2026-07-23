# Project Roadmap: Expensio

This roadmap lists milestones, feature releases, and future plans.

---

## 📍 Version Releases

### 🔖 Version 1.0.0 — Offline MVP & Local Ledger
- **Status**: COMPLETED
- **Description**: Setup standard framework structures, theme maps, and local offline transaction tracking.
- **Features**:
  - Offline-first SQLite database configuration.
  - Expense CRUD operations.
  - Local database seeding templates (food, travel, cash, cards).
  - Budget calculations per calendar month.
  - Category listings and selection modules.

### 🔖 Version 1.1.0 — Identity, Backups & Premium Banners
- **Status**: COMPLETED (Current Version)
- **Description**: Add security, premium notification systems, loading progress dialogues, and JSON data backup options.
- **Features**:
  - Firebase Authentication integration (Email/Password, Remember Me).
  - SQLite Profile table UID refactoring (version 4 schema).
  - Reusable floating toast notification overlays (`AppNotificationService`).
  - Backdrop blur status loader card overlays (`LoadingDialog`).
  - Offline JSON data backups with directory picker support.

### 🔖 Version 1.2.0 — Statistics, Custom Entities & Enhancements
- **Status**: IN_PROGRESS
- **Description**: Improve statistics analytics visuals, category configurations, and payment method settings.
- **Features**:
  - Custom category creation icon & color grid picker.
  - Custom payment method managers (banks, mobile wallets).
  - Spending trends over weeks (bar charts) and monthly categories (donut charts).
  - Automated budget constraint notifications when spending approaches 80% and 100% of limits.

---

## 🚀 Future Milestones

### 🔖 Version 2.0.0 — Cloud Sync & Storage
- **Status**: PLANNED
- **Description**: Enable cloud synchronization and external backups.
- **Features**:
  - Postgres API Sync engine (reconciles SQLite operations with REST endpoints).
  - User session tokens management.
  - Firebase Cloud Storage attachments backup (stores receipts in the cloud).
  - Multiple currency profiles with active exchange rates conversions.

### 🔖 Version 3.0.0 — Smart OCR & AI Insights
- **Status**: PLANNED
- **Description**: Leverage artificial intelligence to automate tracking and give personalized advice.
- **Features**:
  - Receipt OCR Scanner (extracts total amounts, vendor names, and item lists from images).
  - AI Financial Advising agent (analyses categories data to recommend savings paths).
  - PDF/CSV monthly accounting report generators.
  - Recurring billing automation configurations.
