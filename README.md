# Shared GitHub conventions

This public repository is the home for reusable GitHub conventions and lightweight repository-management tools across `bastiegag`'s personal repositories. It provides shared default Issue Forms and a pull request template, centralized label configuration, and Copilot instruction guidance with opt-in synchronization tooling.

GitHub does **not** automatically inherit repository labels from this `.github` repository. Use the provided script to synchronize labels explicitly. Repository-specific labels remain supported and are preserved.

## Repository structure

- `.github/copilot-instructions.md` — conventions for work in this repository.
- `.github/ISSUE_TEMPLATE/` — shared Bug, Feature, and Task Issue Forms.
- `.github/PULL_REQUEST_TEMPLATE.md` — shared pull request description template.
- `config/labels.yml` — the source of truth for shared labels.
- `config/copilot-common.md` — technology-independent shared Copilot guidance.
- `config/copilot-repositories.yml` — explicit opt-in allowlist for Copilot instruction synchronization.
- `scripts/sync-labels.sh` — safe, opt-in label synchronization via GitHub CLI.
- `scripts/sync-copilot-instructions.sh` — dry-run-first Copilot instruction synchronization that prepares reviewable pull requests.
- `tests/sync-copilot-instructions.test.sh` — mocked CLI tests for the instruction synchronizer.
- `docs/label-management.md` — usage, behavior, and migration guidance.
- `docs/label-migration.md` — label inventory, approved retirement record, and remaining candidates.
- `docs/repository-setup.md` — onboarding checklist for future personal repositories.
- `docs/copilot-management.md` — Copilot instruction architecture, repository audit, synchronization, and adoption guidance.
- `docs/issue-management.md` — native issue type conventions and migration record.
- `docs/issue-templates.md` — shared Issue Forms, inheritance, and adoption guidance.
- `docs/pull-request-management.md` — shared pull request conventions, lifecycle, and inheritance audit.
- `docs/issue-fields.md` — shared issue fields, original audit, and completed migration.
- `docs/project-management.md` — Project conventions, original read-only audit, and approved configuration record.

Project workflows and other project-specific configuration are not inherited from this repository.

## Requirements

- Bash (macOS and Linux)
- [GitHub CLI](https://cli.github.com/) (`gh`), authenticated to GitHub
- [Mike Farah `yq`](https://github.com/mikefarah/yq) **version 4.x**

On macOS, install `yq` with `brew install yq`. On Linux, install the Mike Farah `yq` v4 release for your platform. Other `yq` implementations and versions are not supported.

Authenticate with `gh auth login` and verify with `gh auth status`. Previewing needs permission to read repository metadata and labels. Applying changes requires permission to create and edit labels in each selected repository. The script does not request or print credentials.

## Manage shared labels

Edit `config/labels.yml` to add or change a shared label's name, six-digit hexadecimal color, or description. Keep names lowercase and do not add labels that duplicate native GitHub issue types, issue fields, project statuses, or issue closure reasons. Review possible pull-request uses separately; native issue metadata does not replace labels on pull requests. Review [label management](docs/label-management.md) before changing the shared set.

Preview before applying:

```sh
./scripts/sync-labels.sh --repo bastiegag/dwmc-client --dry-run
./scripts/sync-labels.sh --all --dry-run
```

After reviewing the report, apply explicitly:

```sh
./scripts/sync-labels.sh --repo bastiegag/dwmc-client --apply
./scripts/sync-labels.sh --all --apply
```

Dry-run is the default; the script never writes to GitHub without `--apply`. To initialize shared labels on a new personal repository, create that repository separately, preview it with `--repo OWNER/REPOSITORY --dry-run`, then apply only after reviewing the output. Synchronization never creates repositories.

See [docs/label-management.md](docs/label-management.md) for detailed examples, guarantees, and limitations.

The label inventory, automation review, and approved retirement of the
legacy `bug` and `enhancement` labels across the five opted-in repositories
are recorded in [docs/label-migration.md](docs/label-migration.md). Native
Bug replaces `bug`; Feature or Task replaces `enhancement` depending on
issue scope. No other labels or assignments were changed. The `duplicate`
and `wontfix` candidates remain pending separate review and approval.

## Onboard a repository

Use the step-by-step [repository setup guide](docs/repository-setup.md) for
shared labels, native issue types and fields, inherited templates, optional
Copilot enrollment, Projects, workflows, and validation.

## Shared Copilot instructions

Copilot instructions in this repository are not automatically inherited by
other repositories. The shared source is `config/copilot-common.md`; the
synchronizer preserves repository-specific instructions outside explicit
managed-section markers.

Synchronization is limited to repositories explicitly listed in
`config/copilot-repositories.yml`: `.github`, `amped`, `dwmc-api`,
`dwmc-client`, and `portfolio`. All other repositories are excluded by
default, including in `--repo` mode. Add a future repository to the allowlist
in a reviewed change before synchronizing it. This scope policy applies only
to Copilot instruction synchronization; it does not change label
synchronization.

The first rollout PRs for `amped`, `dwmc-api`, `dwmc-client`, and `portfolio`
have merged. Out-of-scope PRs for `bastiegag`, `formtastic`, and `sushikiriz`
were closed. `bastiegag/dwmc#16` remains open because GitHub blocks writes to
the archived repository. The current allowlisted dry-run reports five
eligible and unchanged repositories; see
[the rollout record](docs/copilot-management.md).

Preview the complete personal-repository report before proposing any changes:

```sh
./scripts/sync-copilot-instructions.sh --all --dry-run
./scripts/sync-copilot-instructions.sh --repo bastiegag/dwmc-client --dry-run
```

Dry-run is the default. Applying requires explicit approval of the report and
creates a dedicated branch and reviewable pull request; it never writes
directly to another repository's default branch:

```sh
./scripts/sync-copilot-instructions.sh --repo OWNER/REPOSITORY --apply
```

The script uses the already-required Mike Farah `yq` v4 parser to validate the
allowlist.

Run the shell and mocked-CLI checks with:

```sh
bash -n scripts/sync-copilot-instructions.sh tests/sync-copilot-instructions.test.sh
bash tests/sync-copilot-instructions.test.sh
```

See [docs/copilot-management.md](docs/copilot-management.md) for the audit,
managed-section rules, safety behavior, Copilot instruction mechanisms, and
future repository adoption steps.

## Issue type conventions

Use native GitHub issue types consistently: **Bug** for incorrect or unexpected application behavior, **Feature** for new product functionality, and **Task** for technical work, improvements, maintenance, refactoring, or documentation. The legacy `bug` label was removed from the five approved repositories; native **Bug** replaces it. The legacy `enhancement` label was removed; native **Feature** or **Task** replaces it according to actual scope. Labels provide complementary context, not duplicate issue types. See [docs/issue-management.md](docs/issue-management.md) and [docs/label-migration.md](docs/label-migration.md) for the conventions and migration record.

## Shared issue templates

GitHub's default community health file mechanism provides the Bug report,
Feature request, and Technical task forms to owned repositories without local
issue templates. Blank issues remain enabled. Local templates or
configuration can override the shared template directory; see
[docs/issue-templates.md](docs/issue-templates.md) for the repository audit,
native metadata limitations, and safe adoption guidance. Issue Forms set the
native issue type but do not set Priority, Area, or Effort.

## Shared pull request template

GitHub's default community health file mechanism supplies the shared pull
request template to owned repositories without a local template. Repository-
specific validation remains in each project's documentation. See
[docs/pull-request-management.md](docs/pull-request-management.md) for title,
issue-linking, validation, Project lifecycle, and Copilot conventions.

## Issue fields

Use native account-level issue fields for **Priority**, **Effort**, and
**Area** rather than duplicating those values in labels or Project custom
fields. The existing fields and their approved issue values are recorded in
[docs/issue-fields.md](docs/issue-fields.md). Preserve project-specific
fields such as Status and Phase.

## GitHub Projects

Use the existing Status options without renaming Todo, and keep project
statuses distinct from issue types and shared issue fields. See
[docs/project-management.md](docs/project-management.md) for the original
audit and the approved configuration now applied to Projects #6 and #4,
including workflow safeguards, repository intake, standard views, and API
limitations. Native status synchronization can close or reopen issues.
Project settings are not automatically inherited from this repository;
future changes to Projects, views, workflows, issue statuses, or Phase
assignments still require explicit approval.
