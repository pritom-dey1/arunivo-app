# Agent Working Instructions — Arunivo Mobile App

These instructions govern all AI assistant and agent interactions in this repository.

1. **Read `context.md` before starting any task.** Understand the product scope, target market, constraints, and confirmed requirements before proposing or making changes.
2. **Read the relevant feature documentation before changing code.** Consult `docs/` (such as `docs/architecture.md`, `docs/scope.md`, and `docs/security.md`) to verify conventions and boundaries.
3. **Inspect existing files before generating new ones.** Never guess the state of the codebase. Check existing files, imports, and tests before creating or modifying code.
4. **Preserve unrelated user changes.** Do not overwrite, reformat, or delete code or comments unrelated to the current task.
5. **Follow the feature-first structure.** Place feature code inside `lib/features/<feature>/`. Shared code belongs in `lib/shared/` or `lib/core/` only when genuinely cross-cutting.
6. **Prefer small, testable, maintainable changes.** Deliver code incrementally. Avoid massive rewrites or premature abstractions.
7. **Do not add dependencies or scope without justification.** Never introduce new packages in `pubspec.yaml` without explicit authorization and clear necessity.
8. **Never claim a command or test passed unless actually executed.** Run the real tools (e.g., `flutter analyze`, `flutter test`), inspect their exit codes and output, and report genuine results.
9. **Never implement unresolved business rules silently.** If a business rule (such as cancellation timeouts, payment gateway, or moderation workflows) is listed as an open decision in `docs/decisions.md` or `context.md`, do not guess or hardcode an assumption without owner guidance.
10. **Update context and documentation when an approved decision changes.** Keep `context.md`, `docs/decisions.md`, and `docs/tasks.md` in sync with approved product evolutions.
11. **Keep sensitive data and credentials out of source control.** Never commit API keys, service-role keys, tokens, or personal medical/donor records into Git. Respect `.gitignore`.
12. **Report changes, checks, limitations, and remaining questions.** Always end your report with concrete details: modified files, commands executed, limitations, and open decisions requiring owner input.
