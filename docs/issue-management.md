# Issue types and issue management

Use GitHub's native issue type field to describe the primary purpose of an issue. Labels may add supplementary context, but they must not replace or duplicate the issue type.

Use the shared [Issue Forms](issue-templates.md) when available. They set the
native Bug, Feature, or Task type at issue creation; Priority, Area, and
Effort still need to be assigned through the existing issue-field controls.

Priority, effort, and area are separate metadata dimensions; use native issue
fields for them rather than creating labels or Project custom fields. See
[issue-field conventions and audit](./issue-fields.md). That document records
a read-only audit and does not authorize field or issue-value changes.

## Standard issue types

| Type | Definition | Examples |
| --- | --- | --- |
| **Bug** | Incorrect or unexpected application behavior. | A route returns an error when it should work; an existing calculation produces an incorrect result. |
| **Feature** | New product functionality. | A new user-facing capability, component, or workflow. |
| **Task** | Technical work, improvements, maintenance, refactoring, or documentation. | Dependency maintenance, CI changes, testing, code restructuring, or documentation work. |

Use one type for the issue's primary outcome. For work that combines a feature with implementation tasks, classify by the primary deliverable and ask the maintainer when that distinction is unclear.

## Classification guidelines

1. Read the title, description, acceptance criteria, and relevant linked context.
2. Check any current type assignment and preserve it when it remains valid.
3. Use labels only for complementary context; they do not determine the issue type. The legacy `bug` and `enhancement` label definitions were removed from the five approved repositories. If encountered in historical or other repositories, classify from the issue scope rather than the label.
4. If the description is missing or the primary outcome is unclear, leave the issue unassigned and request maintainer classification rather than guessing.
5. Do not change closed issues as part of a classification pass.

### Examples

- “Direct navigation to a valid route returns a 404” describes unexpected behavior: **Bug**.
- “Add a new data-display component for consumers” adds product functionality: **Feature**.
- “Upgrade a vulnerable transitive dependency” is technical maintenance: **Task**.
- “Document the production deployment checklist” is documentation work: **Task**.
- “Improve the component library” is too broad on its own; request scope before choosing **Feature** or **Task**.

## Issue types and labels

Issue types are a single native classification field. Labels remain useful for additional topics such as `security`, `deployment`, `accessibility`, and `testing`, and for repository-specific workflows. A type and a complementary label can coexist on the same issue. Do not use labels to duplicate issue types. In the five approved repositories, native **Bug** replaces the retired `bug` label; native **Feature** or **Task** replaces `enhancement`, according to the issue's actual scope.

Use this guidance when encountering the retired labels in historical issues or repositories not included in the approved removal:

| Historical label | Native type guidance |
| --- | --- |
| `bug` | **Bug** when the issue describes incorrect or unexpected behavior. Confirm from the issue itself. |
| `enhancement` | **Feature** for new product functionality; **Task** for technical improvements. Inspect the issue. |
| `documentation` | **Task** |
| `refactor` | **Task** |
| `dependencies` | **Task** |
| `technical-debt` | **Task** |
| `testing` | **Task** |

This table is a review aid, not an automatic label-to-type mapping. The
approved retirement removed `bug` from all five opted-in repositories and
`enhancement` from those repositories, including its assignment on closed
`amped#2`. That issue remains Task with its completed closure reason. No
other labels or issue assignments were changed; see
[`label-migration.md`](label-migration.md).

## Configuration and API support

The audit found all three standard issue types enabled across the active personal repositories. GitHub's documented `GET /repos/{owner}/{repo}/issue-types` endpoint lists the enabled issue types inherited from the repository owner. No per-repository setup is needed for the audited repositories.

GitHub also documents personal-account issue type management through:

- `GET /user/issue-types` to list the authenticated user's types.
- `POST /user/issue-types` to create a personal-account type.
- `PUT /user/issue-types/{issue_type_id}` to update one.

For OAuth apps and classic personal access tokens, listing requires `read:user`, and creating or updating requires `user`. Repository issue-type lists are readable with the `repo` scope (or fine-grained token Metadata read permission). Organization issue type management uses separate `/orgs/{org}/issue-types` endpoints and requires organization administrator access; it does not apply to a personal user account.

An issue's type can be assigned at creation through the supported Issue Forms
`type` property or updated through the documented
`PATCH /repos/{owner}/{repo}/issues/{issue_number}` endpoint using its `type`
property. GitHub requires push access to the repository; without it, type
updates may be silently dropped. For existing issues, use the REST endpoint
only after explicit approval and only for reviewed open issues.

For API references, see [personal-account issue types](https://docs.github.com/en/rest/users/issue-types), [repository issue types](https://docs.github.com/en/rest/repos/issue-types), [organization issue types](https://docs.github.com/en/rest/orgs/issue-types), and [updating an issue](https://docs.github.com/en/rest/issues/issues#update-an-issue).

## Original read-only audit snapshot

Audit date: **2026-12-22**, before the approved migration below. Scope: active, non-fork repositories owned by `bastiegag`; archived and `-legacy` repositories were excluded. This section records the original read-only baseline; its unassigned counts and proposals are not the current state.

### Issue type configuration at audit

All 12 eligible repositories expose the same three enabled types, inherited from the personal account:

| Type | Current GitHub description | Color | Proposed convention |
| --- | --- | --- | --- |
| Bug | An unexpected problem or behavior | Red | Incorrect or unexpected application behavior |
| Feature | A request, idea, or new functionality | Blue | New product functionality |
| Task | A specific piece of work | Yellow | Technical work, improvements, maintenance, refactoring, or documentation |

No standard type is missing or redundant. The type names already match the proposed set. GitHub currently assigns red to Bug, blue to Feature, and yellow to Task; the convention does not prescribe colors, so they are left unchanged. The current descriptions are less specific than the convention above. Aligning the account-level descriptions is a proposed change, not part of this read-only audit.

The eligible repositories and open-issue coverage were:

| Repository | Open issues | Assigned type |
| --- | ---: | ---: |
| `bastiegag/.github` | 0 | 0 |
| `bastiegag/dwmc-client` | 1 | 0 |
| `bastiegag/dwmc-api` | 2 | 0 |
| `bastiegag/bastiegag` | 0 | 0 |
| `bastiegag/amped` | 14 | 5 |
| `bastiegag/golf` | 0 | 0 |
| `bastiegag/portfolio-v2` | 0 | 0 |
| `bastiegag/island` | 0 | 0 |
| `bastiegag/portfolio` | 0 | 0 |
| `bastiegag/dwmc` | 0 | 0 |
| `bastiegag/sushikiriz` | 0 | 0 |
| `bastiegag/formtastic` | 0 | 0 |

The `dwmc` repository has issues disabled. Its issue endpoint returned no open issues; it is included in the repository type availability check, but has no issues to classify. Archived repositories `dwmc-client-legacy` and `dwmc-api-legacy` were excluded.

### Open issue classification at audit

This table records the initial state and recommendations. The approved assignments were applied and verified as recorded in **Completed approved migration** below. Empty descriptions were flagged for review; titles and labels alone were not treated as sufficient evidence.

| Issue | Type at audit | Proposed type | Basis / review needed |
| --- | --- | --- | --- |
| [dwmc-client#4](https://github.com/bastiegag/dwmc-client/issues/4) | Unassigned | **Bug** | Description documents valid routes returning Vercel 404 responses. |
| [dwmc-api#2](https://github.com/bastiegag/dwmc-api/issues/2) | Unassigned | **Task** | Production deployment security and operational controls; no confirmed application behavior defect is reported. |
| [dwmc-api#1](https://github.com/bastiegag/dwmc-api/issues/1) | Unassigned | **Task** | Remediation and upgrade of a vulnerable transitive dependency. |
| [amped#17](https://github.com/bastiegag/amped/issues/17) | Task | **Task** (retain) | Storybook controls and documentation conventions. |
| [amped#16](https://github.com/bastiegag/amped/issues/16) | Task | **Task** (retain) | Formatting and editor maintenance. |
| [amped#15](https://github.com/bastiegag/amped/issues/15) | Unassigned | **Feature?** | Starter kits may add product capability; description is empty, so confirm scope. |
| [amped#14](https://github.com/bastiegag/amped/issues/14) | Unassigned | **Manual review** | “Custom registry” could be a product capability or technical distribution work; description is empty. |
| [amped#13](https://github.com/bastiegag/amped/issues/13) | Unassigned | **Manual review** | npm distribution could be a product capability or publishing infrastructure; description is empty. |
| [amped#12](https://github.com/bastiegag/amped/issues/12) | Unassigned | **Task?** | Compatibility validation suggests technical work; description is empty, so confirm intended outcome. |
| [amped#11](https://github.com/bastiegag/amped/issues/11) | Unassigned | **Feature?** | Feedback components appear to add functionality; description is empty. |
| [amped#10](https://github.com/bastiegag/amped/issues/10) | Unassigned | **Feature?** | Data-display components appear to add functionality; description is empty. |
| [amped#9](https://github.com/bastiegag/amped/issues/9) | Unassigned | **Feature?** | Navigation components appear to add functionality; description is empty. |
| [amped#8](https://github.com/bastiegag/amped/issues/8) | Unassigned | **Feature?** | Overlay components appear to add functionality; description is empty. |
| [amped#7](https://github.com/bastiegag/amped/issues/7) | Unassigned | **Feature?** | Form components appear to add functionality; description is empty. |
| [amped#6](https://github.com/bastiegag/amped/issues/6) | Task | **Review; retain pending approval** | The detailed scope adds public layout components, which may fit Feature; preserve the current Task assignment until the maintainer confirms the primary outcome. |
| [amped#5](https://github.com/bastiegag/amped/issues/5) | Task | **Review; retain pending approval** | The detailed scope combines component architecture with a new Button; Feature may fit if the new component is the primary outcome. |
| [amped#4](https://github.com/bastiegag/amped/issues/4) | Task | **Task** (retain) | Package distribution and framework compatibility validation. |

At the audit, nine unassigned Amped issues had empty descriptions. The Task assignments on `amped#5` and `amped#6` were flagged for review because of their mixed technical and product scope. The maintainer subsequently approved explicit types for each of these issues. Closed issues were not part of either the audit or migration.

## Completed approved migration

On **2026-12-22**, the maintainer approved the assignments listed below. Before applying them, all 17 issues were re-read and confirmed open, not pull requests, and consistent with the approved titles and descriptions. Issues with empty descriptions were checked against their approved titles. Only the issue `type` property was sent in each update.

| Repository | Updated | Already correct | Failures |
| --- | ---: | ---: | ---: |
| `bastiegag/dwmc-client` | 1 | 0 | 0 |
| `bastiegag/dwmc-api` | 2 | 0 | 0 |
| `bastiegag/amped` | 11 | 3 | 0 |
| **Total** | **14** | **3** | **0** |

- **Updated:** `dwmc-client#4` → Bug; `dwmc-api#1` and `#2` → Task; `amped#5`, `#6`, `#7`, `#8`, `#9`, `#10`, `#11`, `#14`, and `#15` → Feature; `amped#12` and `#13` → Task.
- **Preserved:** `amped#4`, `#16`, and `#17` were already Task and were not rewritten.
- **Verified:** all 17 approved issues were fetched again; each remains open and has the approved type. The labels on updated issues matched their pre-update values.
- **Remaining unassigned open issues:** none across eligible repositories. The `dwmc` issue tracker remains disabled; it has no open issues.
- **Unchanged configuration:** account-level issue type names, descriptions, and colors were not modified. No closed issues, labels, statuses, priorities, milestones, assignees, or relationships were changed.

The initial audit's `GET /user/issue-types` request returned HTTP 403 because the authenticated session lacked `read:user`. No broader permissions were requested. The approved issue assignments succeeded with existing repository access and required push access; the account-level type definitions were not changed.
