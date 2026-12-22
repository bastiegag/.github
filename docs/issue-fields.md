# Shared issue fields

This document records the proposed shared issue-field convention and the
read-only audit of `bastiegag` repositories and Projects. It does not authorize
or perform changes to field definitions, issue values, project views, or
automations.

## Proposed shared fields

Use the account-level issue fields below for consistent metadata across
personal repositories. Reuse an existing field rather than creating another
field with the same meaning.

| Field | Type | Options and guidance |
| --- | --- | --- |
| **Priority** | Single select | **Urgent** — critical or blocking; **High** — important work requiring prompt attention; **Medium** — normal priority; **Low** — non-urgent work. |
| **Effort** | Single select | **XS** — trivial change; **S** — small, straightforward task; **M** — moderate complexity; **L** — significant work; **XL** — complex work that may require decomposition. |
| **Area** | Single select | **Frontend**, **Backend**, **Design System**, **Infrastructure**, **Documentation**, **Tooling**, or **Product**. Select the primary part of the system affected. |

Use Priority to express urgency or importance, not the amount of work. Use
Effort only for a rough size estimate; decompose XL work when practical. Area
describes the primary system or discipline affected, not the issue's status.
Do not guess Priority or Effort when the issue does not provide enough evidence.

The proposed Priority options match GitHub's documented default options.
GitHub documents a default Effort field with **High**, **Medium**, and **Low**
options when issue fields are enabled. The proposed XS–XL scale is therefore a
change to that default option set, not a reason to create a second Effort field.
GitHub documents Start date and Target date as additional defaults; they are
outside this convention and should be preserved.

The convention does not prescribe option colors, field visibility, or pinning
to issue types. Preserve those settings unless a separate, approved decision
requires a change.

## Relationship to issue types, labels, and Projects

- Issue types classify the kind of work: Bug, Feature, or Task. Priority,
  Effort, and Area describe different dimensions and should not be encoded as
  labels.
- Labels remain useful for topics and repository-specific workflows. A label
  such as `documentation` is not automatically redundant with Area=Documentation:
  it may describe the nature of the work rather than its primary area.
- User-level issue fields are defined once and are available on issues in
  repositories owned by that user. Public fields can also be displayed in
  Projects; restricted fields are hidden there. Issue-field values edited in a
  Project table synchronize back to the issue.
- Project custom fields are configured separately for each Project. They do
  not automatically inherit the account-level field schema. Do not duplicate
  Priority, Effort, or Area as Project custom fields; add the account issue
  fields to a Project view only when that view needs them.
- Preserve project-specific fields such as Status, Phase, Iteration, and
  roadmap dates. Project status conventions and migration are explicitly out
  of scope.

See GitHub's documentation for [managing issue fields](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/managing-issue-fields)
and [using issue fields in Projects](https://docs.github.com/en/issues/planning-and-tracking-with-projects/understanding-fields/about-issue-fields).

## Read-only audit

Audit snapshot: **2026-12-22**. Scope was active, non-fork personal
repositories owned by `bastiegag`; archived, forked, and `-legacy`
repositories were excluded. There were 12 eligible repositories, of which
`bastiegag/dwmc` has issue tracking disabled. No field definitions, issue
values, labels, Project views, or workflows were changed.

### Account-level issue fields

The `GET /user/issue-fields` request returned HTTP 403 because the current
authentication lacks `read:user`. No permission expansion was requested.
Consequently, the complete field list, descriptions, option sets, colors,
visibility, and issue-type pinning could not be inspected. The documented
personal-account endpoint is the supported way to list those definitions.

Issue-value reads confirmed that **Priority** and **Area** are single-select
fields used on issues. Only assigned options are visible through those reads;
they are not a complete account configuration:

| Field | Observed assigned options | What remains unknown |
| --- | --- | --- |
| Priority | High, Medium, Low | Full option list, descriptions, colors, visibility, and pinning. Urgent is not assigned in the audited issues. |
| Area | Documentation, Infrastructure | Full option list, descriptions, colors, visibility, and pinning. |
| Effort | No values found on any issue in the eligible repositories, including closed issues. | Whether the field is currently present, its configured options, and its visibility. GitHub documents Effort as a default field when issue fields are enabled, but the account's current definition could not be read. |
| Start date / Target date | No values were observed in the issue-value audit. | Whether either documented default field is present or has values elsewhere. They are outside the proposed shared set. |

The selected Priority and Area options returned gray colors. This is not a
complete option-color inventory. The repository-level
`GET /repos/{owner}/{repo}/issue-fields` route returned 404; issue values are
read through `GET /repos/{owner}/{repo}/issues/{issue_number}/issue-field-values`.

### Existing issue values

The following values were observed on open issues. Empty fields were not
populated during this audit. **Effort had no assigned values** on these issues.

| Issue | Priority | Area |
| --- | --- | --- |
| [dwmc-client#4](https://github.com/bastiegag/dwmc-client/issues/4) | High | Documentation |
| [dwmc-api#1](https://github.com/bastiegag/dwmc-api/issues/1) | — | — |
| [dwmc-api#2](https://github.com/bastiegag/dwmc-api/issues/2) | — | — |
| [amped#4](https://github.com/bastiegag/amped/issues/4) | High | Infrastructure |
| [amped#5](https://github.com/bastiegag/amped/issues/5) | High | — |
| [amped#6](https://github.com/bastiegag/amped/issues/6) | High | — |
| [amped#7–#15](https://github.com/bastiegag/amped/issues) | — | — |
| [amped#16](https://github.com/bastiegag/amped/issues/16) | Low | Infrastructure |
| [amped#17](https://github.com/bastiegag/amped/issues/17) | Medium | Documentation |

The all-state read also found Priority=High on the closed issue
[amped#2](https://github.com/bastiegag/amped/issues/2). It is recorded for
completeness and must not be changed as part of any open-issue migration.

### Project-level field inventory

The account has two public Projects:

| Project | Fields | Items |
| --- | ---: | ---: |
| [Dude, where's my cash?](https://github.com/users/bastiegag/projects/6) | 14 | 3 |
| [Amped](https://github.com/users/bastiegag/projects/4) | 14 | 15 |

Each Project has the same 13 system fields—Title, Assignees, Status, Labels,
Linked pull requests, Milestone, Repository, Reviewers, Parent issue,
Sub-issues progress, Created, Updated, and Closed—plus a custom **Phase**
single-select field. Neither Project has a Project custom field named
Priority, Effort, Area, or Size.

Both **Status** and **Phase** are single-select Project fields. The project-level
**Status** options and colors are Backlog (gray), Todo (blue), In Progress
(yellow), In Review (purple), and Done (green). **Phase** options and colors
are Foundations (purple), Architecture (blue), Core components (green),
Release v1.0 (yellow), and Ecosystem (orange). Phase appears in both Projects
with the same options; it serves project-specific planning and is preserved,
not treated as a duplicate of Area. Status is also preserved and is not being
standardized or migrated.

Current project item values:

| Project | Status / Phase assignments |
| --- | --- |
| Dude, where's my cash? | `dwmc-api#1`: In Progress / no Phase; `dwmc-client#4`: In Progress / Architecture; `dwmc-api#2`: Backlog / no Phase. |
| Amped | `amped#2` (closed): Done / Foundations; `#4`, `#5`, `#16`, `#17`: Todo / Architecture; `#6`: Todo / Core components; `#7–#11`: Backlog / Core components; `#12–#13`: Backlog / Release v1.0; `#14–#15`: Backlog / Ecosystem. |

Both Projects have Development Board (board), Backlog (table), and Roadmap
(roadmap) views; the inspected view filters are empty. Each has the same eight
enabled built-in workflows: Auto-add sub-issues to project, Auto-add to
project, Auto-close issue, Item added to project, Item closed, Item reopened,
Pull request linked to issue, and Pull request merged. The available GraphQL
response exposed workflow names and enabled state, but not their rules or
actions, so field references inside those workflows could not be verified.
Repository workflow searches found no references to Priority, P0–P3, Effort,
Size, Area, or `issue_field_values`; this does not establish what the
Project-level workflow actions do.

The Project field inventory does not include account-level issue fields as
Project columns. Because the Projects are public but account-field visibility
is unknown, this audit cannot distinguish fields that are restricted from
public fields that simply have not been added to a view. No view was changed.

### Labels and automation overlap

No eligible repository had labels named P0, P1, P2, P3, Priority, Size,
Effort, or Area. The text `P1` does appear in the descriptions of `dwmc-api#1`
and `dwmc-api#2`; it is evidence for the proposed High priority, not a label.

The `documentation` label exists in 9 of the 12 eligible repositories. It
appears with Area=Documentation on `dwmc-client#4` and `amped#17`, but also
appears on open issues without that Area value or with a different Area.
Preserve it pending semantic review; do not remove or rename labels. No
matching issue-field references were found in repository workflow files.
Project workflow action details remain unavailable as described above.

## Proposed open-issue migration

This is a proposal only. No issue values were written. Preserve every current
Priority and Area value unless a separately approved correction is made.

| Issue | Current values | Proposed values / follow-up |
| --- | --- | --- |
| `dwmc-client#4` | High; Documentation | Preserve both. |
| `dwmc-api#1` | None | Priority=High is supported by explicit P1 text; Area=Backend is a candidate based on the API/dependency scope. Effort requires maintainer estimate. |
| `dwmc-api#2` | None | Priority=High is supported by explicit P1 text; Area=Infrastructure is a candidate based on production deployment hardening. Effort requires maintainer estimate. |
| `amped#4` | High; Infrastructure | Preserve both. |
| `amped#5` | High; no Area | Area=Design System is supported by the component architecture and Button scope. Effort=XL is a candidate because of the broad architecture and component acceptance criteria; confirm before applying. |
| `amped#6` | High; no Area | Area=Design System is supported by the layout-component scope. Effort=XL is a candidate because several components and responsive behavior are in scope; confirm before applying. |
| `amped#7–#11` | None | Area=Design System is a tentative candidate based on their component titles and Core components project phase. Their descriptions are empty; request maintainer confirmation. Do not infer Priority or Effort. |
| `amped#12–#15` | None | Manual Area review. Their descriptions are empty and compatibility, publishing, registry, and starter-kit work could fit different areas. Do not infer Priority or Effort. |
| `amped#16` | Low; Infrastructure | Preserve both. |
| `amped#17` | Medium; Documentation | Preserve both. |

Map P0→Urgent, P1→High, P2→Medium, and P3→Low only when the issue's actual
context supports the mapping. No P0–P3 labels were found. Map Size to Effort
only where the existing Size value has the same meaning as a rough effort
estimate; no Size labels or Project fields were found. Do not clear meaningful
values or modify closed issues.

## Manual configuration and API limitations

To inspect the current account configuration without the unavailable API
permission, open GitHub account **Settings**, choose **Issue fields** in the
**Planning** section, and record each field's name, description, type,
options, colors, visibility, and issue-type pinning. Compare before changing
anything:

1. Reuse the current Priority field and verify its options against Urgent,
   High, Medium, and Low.
2. Verify whether Effort exists and record all values assigned across the
   account before considering the proposed XS–XL options. GitHub's documented
   field-edit API replaces the complete option set when `options` is supplied;
   preserve existing option IDs and values. Do not create a duplicate Effort
   field.
3. Reuse the observed Area field. Confirm the full option set before adding or
   changing options.
4. Preserve current visibility and pinning unless a separate decision
   explicitly approves changing them. Public issue fields appear in public
   Projects; restricted fields are hidden.
5. To display public issue fields in a Project, use a table view's **Add
   field** control. This changes that Project view and requires separate
   approval. Do not replace the project-specific Status or Phase fields.

The documented personal-account API is
[`GET /user/issue-fields`](https://docs.github.com/en/rest/users/issue-fields);
OAuth app and classic personal access tokens require `read:user` to list
definitions. Creating or updating definitions requires the `user` scope. The
current session received 403 for the list request, and no broader permission
was requested. GitHub's UI and API both support inspecting these settings
without changing them.

Issue values are available through
[`GET /repos/{owner}/{repo}/issues/{issue_number}/issue-field-values`](https://docs.github.com/en/rest/issues/issue-field-values).
Writing values requires push access and triggers notifications. In
particular, `PUT` replaces all values on an issue; do not use it to add one
field without first preserving every existing value. No write endpoint was
used for this audit.

## Recommended next steps

1. Review the current account field definitions and options in Settings or
   with an already authorized `read:user` session; do not broaden the current
   token solely for this audit.
2. Confirm whether the default Effort field still exists and whether any
   relevant values exist outside the audited active repositories before
   approving an option change.
3. Decide option colors, ordering, visibility, and issue-type pinning only if
   the existing configuration needs adjustment.
4. Review the proposed issue values, especially blank-description Amped
   issues, and approve a specific migration before any writes.
5. Separately inspect the built-in Project workflow rules in GitHub's UI if
   their field behavior needs to be audited; the API response used here did
   not expose those rules.
