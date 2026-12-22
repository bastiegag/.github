# Label migration audit

Initial audit date: **2026-12-22**. The inventory and recommendations below
preserve the read-only audit snapshot. A separate, explicitly approved
`bug`/`enhancement` label retirement was completed afterward and is recorded
in [Approved label retirement](#approved-label-retirement-completed). No
issue types, issue fields, Projects, workflows, or integrations were changed.

## Scope and method

The audit covers the five opted-in repositories: `bastiegag/.github`,
`bastiegag/amped`, `bastiegag/dwmc-api`, `bastiegag/dwmc-client`, and
`bastiegag/portfolio`. Archived, legacy, forked, and external repositories
were not included. The central label configuration
[`config/labels.yml`](../config/labels.yml) was not changed.

All repository labels were retrieved with pagination. All-state issue lists
were also paginated; GitHub's issues endpoint includes pull requests, which
were counted separately. The audit inspected the candidate issue types and
closure reasons, repository workflow and Dependabot configuration, relevant
repository documentation, and live view filters for Projects #4 and #6.
Project filters contain no `label:` selectors. The initial audit phase made
no writes; the later approved label retirement is recorded below.

| Repository | Labels | Open issues | Closed issues | Open PRs | Closed PRs |
| --- | ---: | ---: | ---: | ---: | ---: |
| `bastiegag/.github` | 21 | 0 | 0 | 0 | 0 |
| `bastiegag/amped` | 21 | 14 | 1 | 0 | 3 |
| `bastiegag/dwmc-api` | 23 | 2 | 0 | 3 | 4 |
| `bastiegag/dwmc-client` | 22 | 1 | 0 | 3 | 2 |
| `bastiegag/portfolio` | 21 | 0 | 0 | 0 | 3 |

The only closed issue in this inventory is `amped#2`, with native type Task
and closure reason **completed**. No issue was closed as Duplicate or Not
planned. Closed pull requests are included in the label counts below; issue
closure reasons do not replace labels that may be useful on pull requests.

## Pre-migration label inventory and usage snapshot

Each usage cell is **I open/closed; PR open/closed**. `—` means the repository
does not have that label; zero counts mean it exists but has no current
assignment. Descriptions and colors are from the labels before the approved
retirement. The 18 shared labels have their canonical descriptions in
`config/labels.yml`.

| Label | Color | Description | `.github` | `amped` | `dwmc-api` | `dwmc-client` | `portfolio` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `accessibility` | `1D76DB` | Accessibility improvements and compliance | I 0/0; P 0/0 | I 2/1; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `breaking-change` | `7057FF` | Changes requiring migration or compatibility review | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `bug` | `D73A4A` | Something isn't working | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 1/0; P 0/0 | I 0/0; P 0/0 |
| `ci/cd` | `0E8A16` | Continuous integration and delivery | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `dependencies` | `7057FF` | Dependency updates and maintenance | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 3/0 | I 0/0; P 2/1 | I 0/0; P 0/0 |
| `deployment` | `0E8A16` | Deployment and release infrastructure | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 1/0; P 0/0 | I 0/0; P 0/0 |
| `documentation` | `0075CA` | Improvements or additions to documentation | I 0/0; P 0/0 | I 4/1; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `duplicate` | `CFD3D7` | This issue or pull request already exists | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `enhancement` | `A2EEEF` | New feature or request | I 0/0; P 0/0 | I 5/1; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `github_actions` | `000000` | Pull requests that update GitHub Actions code | — | — | I 0/0; P 1/0 | — | — |
| `good first issue` | `7057FF` | Suitable for new contributors | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `help wanted` | `008672` | Additional contributions are welcome | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `invalid` | `E4E669` | This does not appear to be valid | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `javascript` | `168700` | Pull requests that update javascript code | — | — | I 0/0; P 2/0 | I 0/0; P 2/1 | — |
| `nice-to-have` | `BFDADC` | Optional product improvements | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `performance` | `1D76DB` | Performance and resource optimization | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `question` | `D876E3` | Further information is requested | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `refactor` | `7057FF` | Code restructuring without intentional behavior changes | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `security` | `1D76DB` | Security improvements and vulnerabilities | I 0/0; P 0/0 | I 0/0; P 0/0 | I 2/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `technical-debt` | `7057FF` | Technical debt reduction | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `testing` | `1D76DB` | Automated tests and test coverage | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `ui/ux` | `BFDADC` | User interface and experience improvements | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |
| `wontfix` | `FFFFFF` | This will not be worked on | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 | I 0/0; P 0/0 |

## Usage and dependency findings

### Issue types and scope

- `dwmc-client#4` is the only issue with `bug`; it is open, has native type
  **Bug**, and was previously reopened. No pull request in scope has this
  label. The issue type already captures its primary classification.
- `amped` has six issues with `enhancement`: open `#4`, `#5`, `#6`, `#16`,
  and `#17`, plus closed `#2`. Their existing native types are mixed:
  `#4`, `#16`, `#17`, and closed `#2` are **Task**; `#5` and `#6` are
  **Feature**.
- The issue descriptions were inspected. `#4` covers package distribution
  and framework compatibility validation; `#16` editor and formatting
  maintenance; `#17` Storybook and documentation conventions; `#5` component
  architecture plus a Button component; and `#6` public layout components.
  Closed `#2` covers design tokens and styling foundations. The assigned
  types therefore reflect more than the broad `enhancement` label. Do not
  convert all six to Feature or modify the closed issue.
- There are no labels for Priority, Effort/Size, Area, or Status in the
  complete inventory. The existing account-level fields and Project
  lifecycle remain documented in
  [`issue-fields.md`](issue-fields.md) and
  [`project-management.md`](project-management.md).

### Closure reasons and Project filters

GitHub's native **Duplicate** and **Not planned** closure reasons overlap
with the meanings of `duplicate` and `wontfix` for issues, respectively.
Neither label currently appears on an issue or pull request in the five
repositories. The `invalid` label has no exact native closure-reason
equivalent. No current issue has a Duplicate or Not planned closure reason.

Live view filters for Projects #4 and #6 are issue/status filters only:
Backlog uses `is:issue is:open status:backlog,todo`, and Active Work uses
`is:issue is:open status:"In Progress","In Review"`. The other views have
empty filters. None references a label.

### Automation and integrations

- `dwmc-api` has three open Dependabot PRs: `#3` (GitHub Actions group,
  labeled `dependencies` and `github_actions`), and `#4`/`#5` (npm groups,
  labeled `dependencies` and `javascript`). All are authored by
  `dependabot[bot]`.
- `dwmc-client` has Dependabot PRs `#1` and `#3` open and `#2` closed; all
  carry `dependencies` and `javascript` and are authored by
  `dependabot[bot]`.
- The API and client Dependabot files define npm and GitHub Actions groups
  but do not declare explicit `labels:` lists. The observed bot PR assignments
  and label descriptions are still sufficient reason to preserve these
  labels until their source is understood.
- `portfolio`'s Dependabot configuration explicitly requests `dependencies`
  and `security` for npm updates, and `dependencies` and `github-actions` for
  GitHub Actions updates. There are no current label assignments in
  `portfolio`. The exact label `github-actions` is not present in its label
  inventory; this audit does not change or attempt to repair that
  configuration.
- `security` is also used topically on the two open API issues,
  `dwmc-api#1` and `#2`. No checked GitHub Actions workflow adds, removes, or
  filters by the reviewed labels. The workflow trees were complete (not
  truncated); project filters likewise contain no label selectors.

### Search and documentation references

The shared issue guidance says labels supplement, but do not replace, native
issue types. The issue-fields guide explicitly says `documentation` is not
automatically redundant with Area=Documentation. The Project guide documents
native Duplicate/Not planned statuses but does not recommend duplicate or
wontfix labels. Shared Copilot guidance says to reuse relevant labels while
also directing contributors to native issue types and fields; it does not
recommend applying any candidate label in place of native metadata.

Repository Markdown, workflow, and Dependabot configuration was searched for
the reviewed terms. No project-filter or workflow rule references the
candidate labels. The central `config/labels.yml` still includes
`duplicate` and `wontfix`; it is intentionally unchanged pending an explicit
decision.

## Pre-migration validation results

- Mike Farah `yq` **v4.55.1** parsed the canonical configuration; it contains
  18 labels. `bash -n` passed for both synchronization scripts, and
  `git diff --check` passed.
- `./scripts/sync-labels.sh --all --dry-run` made no changes. Across the
  label synchronizer's broader existing scope, it reported 144 unchanged
  shared labels, 27 preserved repository-specific labels, 3 archived/legacy
  repositories excluded, and 0 failures. The five audit repositories had
  90 unchanged shared labels and 18 preserved labels combined, with no
  proposed creates or updates.
- `./scripts/sync-copilot-instructions.sh --all --dry-run` reported all five
  allowlisted repositories unchanged, 0 proposed changes, 0 conflicts,
  0 skipped repositories, and 0 errors. Its heuristic conflict scan found no
  known high-risk contradictory phrases; the script still requires manual
  review and does not prove semantic compatibility.
- The three shared Issue Forms and pull request template are tracked in the
  central repository. The issue-type, issue-field, and Project lifecycle
  documentation remains consistent with the audit findings.
- Live Project view filters for Projects #4 and #6 contain no label filters.

## Classification

This classification records the initial audit. The `bug` and `enhancement`
retirement it recommended is complete below; the `duplicate` and `wontfix`
candidates remain unapproved.

| Classification | Labels | Evidence and recommendation |
| --- | --- | --- |
| **KEEP** | `accessibility`, `performance`, `testing`, `refactor`, `technical-debt`, `breaking-change`, `deployment`, `ci/cd`, `ui/ux`, `nice-to-have`, `documentation`, `question`, `good first issue`, `help wanted`, `invalid` | These labels provide topical, contribution, or triage context not represented precisely by the reviewed native fields. `documentation` is used on issues with different Area values, confirming that the concepts are not interchangeable. `invalid` is not an exact native closure reason. |
| **AUTOMATION** | `dependencies`, `security`, `github_actions`, `javascript` | Dependabot uses these labels on current bot PRs or explicitly requests them in `portfolio` configuration. `security` also has topical issue use. Preserve them; do not rename or delete while integration behavior is still relevant. |
| **MIGRATE (completed)** | `bug`, `enhancement` | The approved migration removed both definitions from all five repositories and removed their seven assignments. Existing native issue types and issue states were preserved. |
| **REMOVE CANDIDATE** | `duplicate`, `wontfix` | Both have zero current issue and PR assignments and overlap with native Duplicate and Not planned closure reasons for issues. This is only a candidate, not an approved deletion: the labels can also be used on PRs, the canonical config currently includes them, and historical label events were not exhaustively audited. |
| **REVIEW** | — | No remaining label was classified REVIEW. Zero current usage alone is not evidence that a label is redundant. |

The label synchronization script never deletes labels. Removing either
candidate would require a separately approved change to the canonical
configuration and a separate, usage-checked deletion migration; removing a
name from YAML alone would leave existing repository labels in place.

## Approved label retirement completed

The maintainer approved removal of the `bug` and `enhancement` definitions and
their assignments on **2026-12-22**. Both definitions were present in all five
approved repositories with the same original values:

| Label | Original color | Original description |
| --- | --- | --- |
| `bug` | `D73A4A` | Something isn't working |
| `enhancement` | `A2EEEF` | New feature or request |

| Repository | Definitions deleted | Assignments removed |
| --- | --- | --- |
| `bastiegag/.github` | `bug`, `enhancement` | None |
| `bastiegag/amped` | `bug`, `enhancement` | `enhancement` on issues #2, #4, #5, #6, #16, and #17 |
| `bastiegag/dwmc-api` | `bug`, `enhancement` | None |
| `bastiegag/dwmc-client` | `bug`, `enhancement` | `bug` on issue #4 |
| `bastiegag/portfolio` | `bug`, `enhancement` | None |
| **Total** | **10 definitions** | **7 assignments** |

The issue assignments removed were:

| Issue | Removed label | Native type retained | State and closure reason | Priority / Area / Effort retained |
| --- | --- | --- | --- | --- |
| [dwmc-client#4](https://github.com/bastiegag/dwmc-client/issues/4) | `bug` | Bug | Open; `reopened` | High / Infrastructure / S |
| [amped#2](https://github.com/bastiegag/amped/issues/2) | `enhancement` | Task | Closed; `completed` | High / — / — |
| [amped#4](https://github.com/bastiegag/amped/issues/4) | `enhancement` | Task | Open | High / Infrastructure / L |
| [amped#5](https://github.com/bastiegag/amped/issues/5) | `enhancement` | Feature | Open | High / Design System / L |
| [amped#6](https://github.com/bastiegag/amped/issues/6) | `enhancement` | Feature | Open | High / Design System / XL |
| [amped#16](https://github.com/bastiegag/amped/issues/16) | `enhancement` | Task | Open | Low / Infrastructure / S |
| [amped#17](https://github.com/bastiegag/amped/issues/17) | `enhancement` | Task | Open | Medium / Documentation / M |

The native type was not changed on any issue. In particular, closed
`amped#2` remains Task with its completed closure reason.

Preflight confirmed that neither name is in `config/labels.yml`, and found no
workflow, Dependabot, Project filter, or template dependency. The shared Bug
Issue Form uses `type: bug` to set the **native issue type**; it has no
`labels:` setting and remains unchanged. Repository Copilot instructions
refer to native Bug/Feature/Task types or generically to relevant labels; no
obsolete label-specific reference was found, so no repository-specific
instruction was edited.

The pre-migration snapshot was compared with the live state after deletion:

- All 10 requested definitions are absent. The other 98 label definitions
  across the five repositories are unchanged.
- Only the seven listed assignments disappeared. Every other issue and PR
  label assignment is unchanged.
- All 18 issues' native types, states, and closure reasons are unchanged.
- Priority, Area, and Effort values on all 18 issues are unchanged.
- Status and Phase values on all 18 items in Projects #4 and #6 are unchanged.
- No PR label assignment, Dependabot configuration, workflow, template,
  Project filter, or repository-specific Copilot instruction was changed.

## Final validation results

- The five approved repositories now have 19, 19, 21, 20, and 19 labels,
  respectively (98 total). Neither `bug` nor `enhancement` exists in any of
  them.
- `./scripts/sync-labels.sh --all --dry-run` reported 144 unchanged canonical
  labels, 17 preserved repository-specific labels, 3 archived/legacy
  exclusions, and 0 failures. In the five approved repositories it reported
  90 unchanged and 8 preserved, with no creates or updates. The broader
  existing label-sync scope still preserves the two labels in other
  repositories; they were not part of this approved deletion.
- `./scripts/sync-copilot-instructions.sh --all --dry-run` reported 5
  eligible and unchanged repositories, 0 proposed changes, 0 recognized
  conflicts, and 0 errors.
- The mocked Copilot synchronization test suite passed. No separate mocked
  label-synchronization test suite exists; the label script was validated
  with its read-only dry-run.
- Bash syntax passed for both synchronizers. Mike Farah `yq` validated all
  18 canonical labels, confirmed neither retired name is in the configuration,
  validated the five-repository Copilot allowlist, and parsed all three
  Issue Forms. The Issue Forms and PR template are tracked, and
  `git diff --check` passed.

## Plan for remaining removal candidates

The `duplicate` and `wontfix` labels remain in the canonical configuration
and in all five repositories. Their deletion is **not approved** by this
migration. If separately requested:

1. Review whether either label is used or needed on pull requests; native
   issue closure reasons do not replace PR labels.
2. Recheck assignments and historical label events, workflow and Dependabot
   configuration, Project filters, and documentation immediately before any
   change.
3. Obtain explicit approval, then update the canonical configuration and
   handle deletion as a separate operation. The normal synchronization
   script does not delete labels.
4. Verify other labels, assignments, issue metadata, and Project state.

## Risks and limitations

- The audit is a snapshot of current labels and assignments. Removed historical
  label events were not exhaustively enumerated; live zero counts do not prove
  that a label was never used.
- `duplicate` and `wontfix` may remain useful on pull requests, where native
  issue closure reasons do not substitute for labels.
- `javascript` and `github_actions` are assigned to Dependabot PRs, but the
  API/client Dependabot files do not explicitly name them as labels. Preserve
  them until their assignment mechanism is established.
- `portfolio` configures the `github-actions` label with a hyphen, but that
  exact label is absent from the repository inventory. No configuration
  change was attempted.
- GitHub returned transient HTTP 503 errors during a burst of read-only
  requests. Sequential retries succeeded for the complete label/assignment
  inventory and the inspected configuration; no data was written.
- The approved `bug`/`enhancement` retirement is complete. Any migration or
  deletion of the remaining `duplicate`/`wontfix` candidates requires
  separate explicit approval and a fresh pre-change audit.
