# AI Developer Instructions: Expensio

Welcome, AI coding assistant! You are pair-programming with the user on Expensio. Please read and follow this guide carefully to preserve the project's architecture, patterns, and development velocity.

---

## 🧭 Mandatory Handoff & Discovery Workflow

Before writing any code or proposing solutions, you MUST read the project context files in the following order:

1. **[PROJECT_CONTEXT.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/PROJECT_CONTEXT.md)**: Understand the application scope, offline-first strategy, and tech stack dependencies.
2. **[ARCHITECTURE.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/ARCHITECTURE.md)**: Study the Clean Architecture boundaries, repository patterns, and GetX dependency structures.
3. **[DEVELOPMENT_RULES.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/DEVELOPMENT_RULES.md)**: Familiarize yourself with the coding rules (e.g., no logic in UI, use Result wrappers, avoid raw snackbars).
4. **[HANDOFF.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/HANDOFF.md)**: Identify the active working branch, version status, and active tasks.
5. **[FEATURE_TRACKER.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/FEATURE_TRACKER.md)**: Find the feature checklist to avoid duplicate work.

---

## 🛠️ Code Modification Rules

- **Respect Architectural Layers**: When implementing a feature:
  - Place core representations in `domain/entities`. Keep entities free of serialization mappings.
  - Implement JSON/Map serialization and database schemas in `data/models`.
  - Perform SQL and cache calls in `data/datasources`.
  - Map DB errors and return union failures via UseCases in `domain/usecases`.
  - Handle reactive state in `presentation/controllers`.
  - Register all controller builders in `presentation/bindings` using `fenix: true`.
- **Material 3 Only**: Use Material 3 designs. Consume colors exclusively from theme settings (`Theme.of(context)`) or `AppColors`. Never hardcode raw color hex values.
- **Alert Banners**: Use `AppNotificationService` helpers. Never use default browser alerts or raw `Get.snackbar`.
- **Loading Overlays**: Use `LoadingDialog` backdrop blurs for processing delays.

---

## 📝 Work Completion & Maintenance Routine

Whenever you finish a task, implement a feature, or close a session, you MUST update the project context files:

1. **Update [FEATURE_TRACKER.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/FEATURE_TRACKER.md)**: Mark tasks as completed (`[x]`). If a feature is fully completed, change its status to `COMPLETED` and fill in the completion date.
2. **Update [CHANGELOG.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/CHANGELOG.md)**: Document changes under the active version block (or create a new version log if requested). Classify changes into `Added`, `Changed`, `Fixed`, or `Removed`.
3. **Update [HANDOFF.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/HANDOFF.md)**: Log the current progress, describe remaining tasks, record linter warnings or code concerns, and specify the next priority steps.
4. **Update [DECISIONS.md](file:///Users/bs1096/REZA/personal%20project/expensio/ai/DECISIONS.md)**: If you make major architectural design decisions (e.g., changing packages, modifying tables, adding sync layers), add a new Architectural Decision Record (ADR).
