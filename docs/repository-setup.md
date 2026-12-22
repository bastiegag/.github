# Onboard a personal repository

Use this guide to adopt the shared GitHub conventions in a repository owned
by `bastiegag`. Shared labels and community health files do not configure
repository workflows, issue fields, Projects, or Copilot instructions
automatically. Keep product-specific architecture, security, and validation
guidance in the repository itself.

## 1. Prepare the repository

- Create the repository and choose its default branch and visibility.
- Enable Issues if the project will use issues and Issue Forms.
- Add repository-specific architecture, security, development, and testing
  guidance before asking contributors or Copilot to change code.
- Check that the repository is owned by `bastiegag`, is not archived or a
  fork, and is not a legacy repository.
- Do not add a local template directory or Project workflow merely to copy
  this repository. First review the inheritance and ownership notes below.

## 2. Synchronize shared labels

Requirements are Bash, GitHub CLI (`gh`), and Mike Farah `yq` **v4**.
Authenticate with the least privilege needed and confirm the account:

```sh
gh auth status
yq --version
```

Preview only the new repository:

```sh
./scripts/sync-labels.sh --repo bastiegag/NEW-REPOSITORY --dry-run
```

Review every proposed create, update, skip, and preserve action. Apply only
after approving the report:

```sh
./scripts/sync-labels.sh --repo bastiegag/NEW-REPOSITORY --apply
```

The shared configuration contains 18 labels. The retired `bug` and
`enhancement` labels are not part of it: use native issue type Bug, Feature,
or Task instead, and do not create or use those labels in new repositories.
`duplicate` and `wontfix` remain in the canonical configuration pending a
separate review. If a repository already has `bug` or `enhancement`, the
label synchronizer preserves them because it never deletes labels; handle
that separately with explicit approval. The label synchronizer creates
missing canonical labels, updates their colors/descriptions, and preserves
other labels; it never deletes or renames labels or changes issue/PR
assignments. A label absent from the configuration will not be deleted by
removing it from YAML.

`--all` uses the label synchronizer's existing broader repository discovery
scope. It is not limited by the Copilot allowlist. Prefer `--repo` for new
repository onboarding.

## 3. Use native issue types and fields

Use the account-level issue types:

- **Bug** — incorrect or unexpected behavior.
- **Feature** — new product functionality.
- **Task** — technical work, maintenance, improvements, refactoring, tests,
  or documentation.

Inspect the issue's objective and acceptance criteria; do not infer type from
a label or title alone. Native Bug replaces the retired `bug` label. Native
Feature or Task replaces the retired `enhancement` label according to actual
scope. Do not reintroduce either label in the five approved repositories.

Use the existing account-level **Priority**, **Area**, and **Effort** fields
when the issue provides enough information. Do not create labels or Project
custom fields that duplicate them. Do not guess missing values. Follow
[`issue-management.md`](issue-management.md) and
[`issue-fields.md`](issue-fields.md) for definitions, options, and limits.

## 4. Adopt inherited templates

The public `bastiegag/.github` repository provides default Bug, Feature, and
Task Issue Forms and a pull request template for owned repositories that do
not have a local template of the same kind.

- A local `.github/ISSUE_TEMPLATE` directory or issue-template config can
  override the shared Issue Forms. If local forms are needed, copy and
  maintain the complete desired set rather than accidentally suppressing
  shared forms.
- A local pull request template takes precedence over the shared default.
  Keep repository-specific commands out of the shared template and document
  them locally.
- Issue Forms set the native issue type, but cannot set Priority, Area, or
  Effort. Assign those native fields after issue creation when supported by
  the issue context.
- Templates do not configure labels, milestones, assignees, Projects, or
  workflows.

See [`issue-templates.md`](issue-templates.md) and
[`pull-request-management.md`](pull-request-management.md) before adding
local overrides.

## 5. Optionally enroll in shared Copilot instructions

Copilot instructions are not inherited automatically. Enrollment is
explicitly limited to the repositories listed in
[`config/copilot-repositories.yml`](../config/copilot-repositories.yml).
Adding a repository requires a reviewed change to that allowlist. The
allowlist does not affect label synchronization.

After approval, preview the selected repository:

```sh
./scripts/sync-copilot-instructions.sh --repo bastiegag/NEW-REPOSITORY --dry-run
```

Review conflicts and proposed changes. Apply only with explicit approval:

```sh
./scripts/sync-copilot-instructions.sh --repo bastiegag/NEW-REPOSITORY --apply
```

Apply prepares a dedicated branch and reviewable pull request; it does not
push directly to the default branch or merge. The managed markers delimit the
shared section. Keep architecture, domain rules, security constraints,
validation commands, and all other repository-specific instructions outside
that section. Do not edit the managed section manually. Review
[`copilot-management.md`](copilot-management.md) for precedence, supported
instruction mechanisms, and limitations.

## 6. Configure Projects separately

Projects are not inherited or synchronized by these scripts. If the
repository should participate in a Project:

1. Confirm which Project and repository association are intended.
2. Use the existing **Backlog**, **Todo**, **In Progress**, **In Review**,
   and **Done** lifecycle. In Review is not completion.
3. Use the account-level Type, Priority, Area, and Effort fields rather than
   creating duplicates.
4. Configure issue intake, views, and workflows explicitly and review their
   effects before applying changes.
5. Preserve status synchronization, Phase values, issue states, and existing
   items unless a separately approved change requires otherwise.

Projects #4 and #6 have repository-specific intake limits and workflows; do
not assume that a new repository should be added to either. Follow
[`project-management.md`](project-management.md) and obtain explicit
approval before changing Projects, fields, views, or workflows.

## 7. Configure workflows and integrations locally

GitHub Actions workflows, Dependabot, branch protection, release tooling,
security policies, and repository settings are not inherited from the
central `.github` repository. Add and validate only the integrations the
project needs. Use least privilege and preserve automation-managed labels
and settings. Do not assume a label name is unused without checking
workflows, Dependabot, Projects, issues, and pull requests.

Keep deployment, test, release, and security commands in repository-specific
documentation. Follow local instructions rather than substituting generic
commands from another project.

## 8. Validate adoption

Before declaring setup complete:

```sh
gh auth status
yq --version
bash -n scripts/sync-labels.sh scripts/sync-copilot-instructions.sh
./scripts/sync-labels.sh --repo bastiegag/NEW-REPOSITORY --dry-run
```

For Copilot-enrolled repositories, also run:

```sh
bash tests/sync-copilot-instructions.test.sh
./scripts/sync-copilot-instructions.sh --repo bastiegag/NEW-REPOSITORY --dry-run
```

Run the target repository's documented test, lint, type-check, build, and
security checks as applicable. Verify that native types and issue fields are
available, inherited templates are visible, and any Project association is
correct. Report skipped or unavailable checks; do not claim unrun checks
passed.

The repository currently has a mocked Copilot synchronization test suite.
Label synchronization is covered by configuration validation and its
read-only dry-run; there is no separate mocked label-synchronization test
suite at this time.
