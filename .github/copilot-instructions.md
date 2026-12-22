# Copilot instructions

<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->
# Shared Copilot instructions

## Engineering

- Prefer simple, maintainable solutions that follow the repository's existing architecture and conventions.
- Keep changes focused on the request. Avoid unrelated refactoring, unnecessary dependencies, and unnecessary abstractions.
- Inspect existing implementations and reuse established components, utilities, and patterns before adding new ones.
- Preserve backward compatibility unless a breaking change is explicitly required.
- Write clear, consistent code; avoid duplication and handle errors and edge cases appropriately.

## Security and accessibility

- Never expose credentials, secrets, or access tokens. Preserve authentication and authorization boundaries, validate untrusted input, and follow least-privilege principles.
- Do not weaken security controls to make tests pass. Report newly identified security concerns separately when they are outside the requested scope.
- Preserve accessibility requirements in user-facing changes, including semantic markup, keyboard navigation, focus management, and accessible names. Follow repository-specific accessibility standards and validate where appropriate.

## Testing and documentation

- Follow repository-specific validation commands and coding standards. Add or update relevant automated tests and consider regression coverage.
- Run appropriate checks before declaring work complete. Report actual results and explicitly identify skipped, failed, or unavailable checks; never claim an unexecuted test passed.
- Do not weaken tests merely to obtain passing results.
- Update relevant documentation when behavior, architecture, configuration, or public interfaces change. Keep it aligned with implementation and document breaking changes and migrations without unnecessary duplication.

## Git and scope

- Use focused, descriptive commits and follow repository-specific branch and commit conventions.
- Do not overwrite unrelated user changes or commit generated files unless required. Never commit secrets.
- Do not force-push, merge pull requests, or delete branches without authorization.

## GitHub issues

- Follow the shared guidance for [issue types](https://github.com/bastiegag/.github/blob/main/docs/issue-management.md), [issue fields](https://github.com/bastiegag/.github/blob/main/docs/issue-fields.md), and [Issue Forms](https://github.com/bastiegag/.github/blob/main/docs/issue-templates.md).
- Use native issue types **Bug**, **Feature**, and **Task**, and the existing account-level **Priority**, **Area**, and **Effort** fields. Reuse relevant existing labels.
- Create clear, actionable issues with testable acceptance criteria. Do not guess missing requirements or invent metadata; verify the intended Project association.

## Pull requests

- Follow the shared [pull request template and management guide](https://github.com/bastiegag/.github/blob/main/docs/pull-request-management.md).
- Inspect the actual diff, summarize meaningful changes, link relevant issues, report real validation results, and identify remaining limitations.
- Use closing keywords only when the pull request completes the issue. Do not mark incomplete work as complete.

## GitHub Projects

- Follow the shared lifecycle: **Backlog**, **Todo**, **In Progress**, **In Review**, and **Done**. Never treat In Review as completion.
- Respect native issue-status synchronization. Do not modify Project statuses, fields, workflows, or views unless explicitly requested.

## Completion reports

Report implemented changes, relevant validation results, known limitations, remaining work, and changes intentionally excluded from scope. Keep reports concise and evidence-based.
<!-- END SHARED COPILOT INSTRUCTIONS -->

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
- Be aware that native status synchronization can close or reopen issues. In Projects #6 and #4, status sync remains On; Auto-close issue, Pull request linked to issue, Pull request merged, and Item closed are Off. Item added and Item reopened remain On and set Backlog, subject to matching native issue status. Review [the Project management guide](../docs/project-management.md) before proposing workflow changes.
- The current plan permits only one Auto-add workflow in the DWMC Project. It covers open issues from `dwmc-client`; add relevant `dwmc-api` issues manually. Do not remove the client workflow or introduce a custom Action to bypass the plan limit.
- Do not create Projects or change Project views, workflows, status synchronization, repository associations, issue statuses, or Phase assignments without explicit approval.

## Creating issues

- Choose the repository based on scope: client issues go in `dwmc-client`, API issues in `dwmc-api`, and Amped issues in `amped`.
- Use the shared Bug report, Feature request, or Technical task Issue Form structure where available. Write a concise, action-oriented title without a mandatory type prefix, explain the objective and relevant implementation context, and include testable acceptance criteria.
- Assign the corresponding native issue type. The shared forms set Bug, Feature, or Task directly; for blank issues or repositories with local templates, verify or assign the type separately.
- Assign Priority, Area, and a preliminary Effort estimate when the issue provides enough context. Issue Forms cannot set these account-level issue fields; use the existing native issue-field controls after creation. Leave uncertain values unassigned and report them.
- Reuse existing relevant labels without using labels as substitutes for native types or fields.
- Verify the appropriate Project association. DWMC client issues belong in Project #6 and are auto-added; DWMC API issues also belong in Project #6 but must be added manually under the current plan limit; Amped issues belong in Project #4 and are auto-added. Follow the [Project management guide](../docs/project-management.md).
- Do not hardcode Project IDs, assignees, milestones, or project-specific phases in shared forms. Preserve the target repository's existing Project workflows.
- Report metadata or Project associations that could not be assigned. Do not create test issues.

The shared forms and adoption guidance are documented in
[`docs/issue-templates.md`](../docs/issue-templates.md). These instructions
are not automatically inherited by other repositories; use them only when
they are available in the target repository's Copilot context.

## Preparing pull requests

- Inspect the actual branch diff, including staged and unstaged changes, before describing or reviewing a pull request.
- Identify related issues and use a concise, descriptive title. Keep the pull request focused on one coherent change.
- Explain the purpose, impact, and relevant architectural or behavioral changes accurately.
- Report validation commands that were actually run and their results. Clearly identify checks not run or incomplete; never claim unexecuted tests passed.
- State known limitations and remaining work. Include before-and-after screenshots or recordings for significant visual changes when useful.
- Use a draft pull request while implementation is incomplete; mark it ready for review only when appropriate.
- Use closing keywords only when all relevant issue acceptance criteria are satisfied and the issue should close. GitHub only interprets them when the pull request targets the repository's default branch; preserve issues that need additional pull requests.
- Leave checklist items unchecked unless the diff or validation supports checking them.
- Follow the target repository's instructions and validation requirements; do not assume these repository-scoped instructions are inherited elsewhere.
- Follow [Project lifecycle guidance](../docs/pull-request-management.md): draft and review states are progress signals, not completion, and no issue should close merely because it enters In Review.

The shared pull request template and audit are documented in
[`docs/pull-request-management.md`](../docs/pull-request-management.md).

The label synchronization script only creates or updates the shared labels in `config/labels.yml`. It preserves all other labels and never changes issue or pull request assignments.

The canonical shared Copilot guidance is in `config/copilot-common.md`.
Repository-level Copilot instructions are not automatically inherited; use
[`docs/copilot-management.md`](../docs/copilot-management.md) and the
dry-run-first `scripts/sync-copilot-instructions.sh` for explicit adoption.
Only repositories in `config/copilot-repositories.yml` are eligible:
`.github`, `amped`, `dwmc-api`, `dwmc-client`, and `portfolio`. Do not
synchronize another repository until it has been explicitly added to that
allowlist. This policy does not change label synchronization.
The initial rollout PRs for the four opted-in repositories have merged.
Out-of-scope PRs for `bastiegag`, `formtastic`, and `sushikiriz` are closed;
`bastiegag/dwmc#16` remains open because its repository is archived and
GitHub blocks writes. Do not attempt to bypass that restriction or delete
branches. The latest allowlisted dry-run reports all five eligible
repositories unchanged.
Do not synchronize to other repositories until the full dry-run report has
been reviewed and explicitly approved. The synchronizer preserves content
outside the managed markers and prepares reviewable pull requests rather than
writing to default branches.
