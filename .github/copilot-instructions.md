# Copilot instructions

These conventions are intended for work in this `.github` repository. They do not automatically apply to other repositories; cross-repository adoption requires an explicit, supported mechanism.

- Reuse existing labels and do not create new labels unnecessarily.
- Do not duplicate native GitHub metadata using labels.
- Use lowercase names for custom labels.
- Use native issue types for Bug, Feature, and Task.
- Preserve repository-specific labels used by integrations, automation, and local workflows.
- Never delete or rename labels without explicit approval.
- Prefer the centralized label configuration over repository-specific duplication for shared labels.

The synchronization script only creates or updates the shared labels in `config/labels.yml`. It preserves all other labels and never changes issue or pull request assignments.
