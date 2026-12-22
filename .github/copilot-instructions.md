# Copilot instructions

These conventions are intended for work in this `.github` repository. They do not automatically apply to other repositories; cross-repository adoption requires an explicit, supported mechanism.

- Reuse existing labels and do not create new labels unnecessarily.
- Do not duplicate native GitHub metadata using labels.
- Use lowercase names for custom labels.
- Use native issue types: Bug for incorrect or unexpected behavior, Feature for new product functionality, and Task for technical work, improvements, maintenance, refactoring, or documentation.
- Inspect an issue's title, description, and relevant context before assigning its type; never infer a type from labels alone.
- Preserve existing valid issue type assignments. Do not change closed issues or issue metadata without explicit approval.
- Preserve repository-specific labels used by integrations, automation, and local workflows.
- Never delete or rename labels without explicit approval.
- Prefer the centralized label configuration over repository-specific duplication for shared labels.
- Prefer native account-level issue fields for Priority, Effort, and Area; do not duplicate them as labels or Project custom fields.
- Preserve existing issue-field values and project-specific fields such as Status and Phase. Do not guess Priority or Effort when issue context is insufficient.
- Do not create, delete, rename, or change issue fields or their values without explicit approval. Consult [the issue-field audit and convention](../docs/issue-fields.md).
- Use the native Project Type field for issue types and the existing public account-level Priority, Effort, and Area fields in views where useful; do not create duplicates.
- Keep the shared Status names and meanings documented in [the Project management guide](../docs/project-management.md). In particular, Todo is not Ready, and In Review is not Done.
- Treat linked and merged pull requests as progress or review signals, not proof that all work for an issue is complete. Preserve issues that still require additional pull requests.
- Be aware that status synchronization can close or reopen issues. The existing Projects also have an Auto-close issue rule on In Review; do not modify or rely on Project status workflows without reviewing the documented risk.
- Do not create Projects or change Project views, workflows, status synchronization, repository associations, issue statuses, or Phase assignments without explicit approval.

The label synchronization script only creates or updates the shared labels in `config/labels.yml`. It preserves all other labels and never changes issue or pull request assignments.
