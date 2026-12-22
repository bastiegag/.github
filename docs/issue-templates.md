# Shared issue templates

This guide describes the default GitHub Issue Forms maintained in this
repository. They standardize issue descriptions while leaving repository-
specific labels, Projects, and workflow configuration under their respective
owners' control.

## Available forms

| Form | Native issue type | Use for |
| --- | --- | --- |
| [Bug report](../.github/ISSUE_TEMPLATE/bug.yml) | Bug | Incorrect or unexpected behavior. |
| [Feature request](../.github/ISSUE_TEMPLATE/feature.yml) | Feature | A new product capability or functionality. |
| [Technical task](../.github/ISSUE_TEMPLATE/task.yml) | Task | Maintenance, improvements, refactoring, testing, or documentation. |

Each form asks for a concise summary and testable acceptance criteria where
appropriate. The Bug report requires current behavior, expected behavior, and
reproduction steps; Environment, additional context, and acceptance criteria
are optional. The Feature request requires motivation, a proposed solution,
and acceptance criteria; scope, alternatives, and additional context are
optional. The Technical task requires context/objective and acceptance
criteria; scope, validation, dependencies/constraints, and additional context
are optional.

Titles are written by the issue author. Use a concise, action-oriented title;
do not add mandatory `[BUG]`, `[FEATURE]`, or similar prefixes. `config.yml`
allows blank issues for quick notes, automated issue creation, and
Copilot-generated issues.

## Native metadata

GitHub's Issue Forms schema supports the top-level `type` property. The shared
forms use `bug`, `feature`, and `task`, which select the existing native issue
types **Bug**, **Feature**, and **Task**. The account-level types were verified
as available in every active eligible repository during the audit below.
Forms do not apply labels that duplicate those issue types.

The documented Issue Forms schema has no supported property for setting the
account-level **Priority**, **Area**, or **Effort** issue-field values. Do not
add custom dropdowns for these fields or invent YAML properties. After issue
creation, a maintainer or Copilot should assign those existing native fields
when the issue provides enough context. Effort is a preliminary estimate;
leave uncertain values unassigned and report them. See
[issue-field conventions](issue-fields.md) for the existing fields and
options.

Use relevant existing labels only when they add useful context. Do not
hardcode Projects, assignees, milestones, or project-specific phases in
shared forms.

## Default inheritance and local overrides

GitHub uses supported default community health files from the public
`bastiegag/.github` repository for repositories owned by `bastiegag` that
lack their own files of that type. This applies regardless of whether the
destination repository is public or private. Issue tracking must be enabled
for users to open issues or see the issue chooser.

Issue-template inheritance has an all-or-nothing override: if a repository
contains any valid issue template or issue-template configuration in its own
`.github/ISSUE_TEMPLATE` directory, GitHub uses that local directory instead
of the default directory. Adding a local `config.yml` can therefore suppress
all shared forms. Do not remove or replace local templates without separate
approval. If local customization is needed, maintain the desired forms in
that repository's own template directory.

The shared `config.yml` keeps blank issues enabled. No contact links, labels,
assignees, Project IDs, or project-specific settings are included.

## Repository and Copilot conventions

Choose the repository based on the work: client issues belong in
`dwmc-client`, API issues in `dwmc-api`, and Amped issues in `amped`. Apply
the corresponding Project convention documented in
[Project management](project-management.md): DWMC client issues are
automatically added to Project #6; DWMC API issues require explicit manual
association because the current plan permits only one native auto-add
workflow; Amped issues are automatically added to Project #4. Verify the
association when creating an issue; do not put Project IDs in shared forms.

Use the matching Bug, Feature, or Task structure, provide implementation
context and testable acceptance criteria, assign the native issue type, and
reuse existing relevant labels. Assign Priority, Area, and a preliminary
Effort only when supported by the issue context. Report any metadata or
Project association that could not be set.

The instructions in this repository's
[`copilot-instructions.md`](../.github/copilot-instructions.md) are not
automatically inherited by other repositories. Repository-specific Copilot
instructions must be adopted separately where needed; template inheritance
does not imply instruction inheritance.

## Repository audit

Read-only audit performed **2026-12-22**. The active, non-fork repositories
owned by `bastiegag` were:

- Public: `.github`, `amped`, `bastiegag`, `dwmc-api`, and `dwmc-client`.
- Private: `dwmc`, `formtastic`, `portfolio`, and `sushikiriz`.

No repository-local issue templates or issue-template configuration files
were found in these repositories, so none currently override the shared
directory. The archived `dwmc-api-legacy` and `dwmc-client-legacy`
repositories were excluded. No forks or external-organization repositories
were included. `dwmc` has issue tracking disabled, so its forms will not be
available unless issue tracking is enabled separately.

Repository-specific `.github/copilot-instructions.md` files were found in
`.github`, `amped`, `dwmc-api`, `dwmc-client`, and `portfolio`. None were found
in `bastiegag`, `dwmc`, `formtastic`, or `sushikiriz`. These local instruction
files do not suppress shared Issue Forms; they are not automatically updated
or inherited from this repository.

The documented repository issue-types API confirmed Bug, Feature, and Task
are enabled in all nine active repositories. The signed-in account's issue
field definitions already provide Priority, Area, and Effort; no definitions
or options were changed. No other repository was modified during this audit.

## New repositories and safe customization

For a future repository owned by `bastiegag`, enable issue tracking if issues
are needed and do not add a local `.github/ISSUE_TEMPLATE` directory unless
you intend to replace the shared templates. GitHub will then offer the shared
forms by default. Review repository-specific instructions and Project
association separately; neither is inherited with the forms.

To customize templates for one repository, first copy all shared forms and
the desired blank-issue configuration into that repository's
`.github/ISSUE_TEMPLATE` directory, then make the repository-specific edits.
Because the local directory overrides the shared set, keep it aligned with
the shared templates as they evolve. Do not introduce unsupported form keys
or duplicate native metadata.

## Validation and limitations

The forms use documented GitHub Issue Forms keys and field types. Field IDs
are unique within each form and contain only letters, numbers, hyphens, and
underscores. Required/optional validation matches the field lists above.
GitHub currently documents Issue Forms as a public-preview feature, so its
schema may change.

GitHub does not expose a documented REST operation to preview whether a
default form is inherited by a particular repository. After publication on
**2026-12-22**, the signed-in issue chooser showed all three shared forms and
the Blank issue option in `dwmc-client` and `amped` (public), and in
`portfolio` (private). Opening the Bug report form in `dwmc-client` showed
the required fields and native Type=Bug. No issue was submitted. This
confirms inheritance across public and private repositories; the audit found
no local template overrides in the other eligible repositories.

The native issue type can be selected by the form, but Priority, Area, and
Effort need post-creation assignment through the existing issue-field
controls. No broader permissions or new dependencies are required.
