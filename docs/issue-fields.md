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
- GitHub Issue Forms can set the native issue type, but the documented form
  schema has no supported key for assigning Priority, Effort, or Area. Assign
  those existing fields after issue creation when there is enough context;
  see [shared Issue Forms](issue-templates.md).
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

## Original read-only audit

Audit snapshot: **2026-12-22**. Scope was active, non-fork personal
repositories owned by `bastiegag`; archived, forked, and `-legacy`
repositories were excluded. There were 12 eligible repositories, of which
`bastiegag/dwmc` has issue tracking disabled. This baseline did not change
field definitions, issue values, labels, Project views, or workflows. The
approved issue-value migration is recorded below.

### Account-level issue fields

The `GET /user/issue-fields` request returned HTTP 403 because the current
authentication lacks `read:user`; no permission expansion was requested.
The account settings UI was subsequently inspected read-only. It lists exactly
three account-level issue fields; all are single-select, Public, and pinned to
issues without a type and to Bug, Task, and Feature.

| Field | Field ID | Configured options | Description |
| --- | ---: | --- | --- |
| Priority | `51140888` | Urgent, High, Medium, Low | Blank |
| Area | `51140918` | Frontend, Backend, Design System, Infrastructure, Documentation, Tooling, Product | Blank |
| Effort | `51779570` | XS, S, M, L, XL | Blank |

All required option names were present, so the existing definitions were
reused. Priority and Area option descriptions were blank. Effort's displayed
option descriptions were XS—“Trival” (as displayed), S—“Small”, M—“Medium”,
L—“Large”, and XL—“Extra large”. These descriptions differ from the fuller
guidance in this document; they were not edited. Field definitions, option
names, IDs, colors, visibility, and pinning were left unchanged.

The original all-state value scan found no Effort values before migration.
The repository-level `GET /repos/{owner}/{repo}/issue-fields` route returned
404; values are read through
`GET /repos/{owner}/{repo}/issues/{issue_number}/issue-field-values`.

### Pre-migration issue values

The following values were present before the approved migration. **Effort had
no values** on these 17 open issues.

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

At this original field audit, both Projects had Development Board (board),
Backlog (table), and Roadmap (roadmap) views, with empty filters. Each had
eight enabled built-in workflows. The original GraphQL query exposed workflow
names and enabled state, but not their rules or actions. A later read-only
Project audit verified the current view configurations, actual workflow
triggers and actions, status synchronization, and repository associations;
see [docs/project-management.md](project-management.md). Repository workflow
searches found no references to Priority, P0–P3, Effort, Size, Area, or
`issue_field_values`; this does not establish what Project-level workflow
actions do.

The account-level Priority, Effort, and Area fields are Public, but were not
included in either Project's field inventory or visible view fields at the
original audit. The signed-in Project UI later showed quick-add controls for
these existing fields and a selectable native Type field; no fields were
added. The current view configuration and proposed use of these fields are
recorded in [docs/project-management.md](project-management.md).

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

## Original migration proposal

This table preserves the audit-stage proposals for historical context. The
maintainer subsequently approved the complete assignment set in the migration
record below.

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
estimate; no Size labels or Project fields were found. These remain general
migration rules; the completed assignments below do not change labels or
closed issues.

## Completed approved migration

On **2026-12-22**, the maintainer approved the assignments below. All 17
issues were confirmed open and their titles and descriptions were inspected
immediately before applying values. The `dwmc-client#4` Area correction from
Documentation to Infrastructure was explicitly approved. Effort values are
preliminary estimates, not measured work.

| Repository | Issue | Priority | Area | Effort |
| --- | --- | --- | --- | --- |
| `dwmc-client` | [#4](https://github.com/bastiegag/dwmc-client/issues/4) | High | Infrastructure | S |
| `dwmc-api` | [#1](https://github.com/bastiegag/dwmc-api/issues/1) | High | Backend | M |
| `dwmc-api` | [#2](https://github.com/bastiegag/dwmc-api/issues/2) | High | Infrastructure | L |
| `amped` | [#4](https://github.com/bastiegag/amped/issues/4) | High | Infrastructure | L |
| `amped` | [#5](https://github.com/bastiegag/amped/issues/5) | High | Design System | L |
| `amped` | [#6](https://github.com/bastiegag/amped/issues/6) | High | Design System | XL |
| `amped` | [#7](https://github.com/bastiegag/amped/issues/7) | Medium | Design System | XL |
| `amped` | [#8](https://github.com/bastiegag/amped/issues/8) | Medium | Design System | XL |
| `amped` | [#9](https://github.com/bastiegag/amped/issues/9) | Medium | Design System | L |
| `amped` | [#10](https://github.com/bastiegag/amped/issues/10) | Medium | Design System | XL |
| `amped` | [#11](https://github.com/bastiegag/amped/issues/11) | Medium | Design System | L |
| `amped` | [#12](https://github.com/bastiegag/amped/issues/12) | Medium | Tooling | L |
| `amped` | [#13](https://github.com/bastiegag/amped/issues/13) | Medium | Infrastructure | M |
| `amped` | [#14](https://github.com/bastiegag/amped/issues/14) | Low | Tooling | XL |
| `amped` | [#15](https://github.com/bastiegag/amped/issues/15) | Low | Tooling | XL |
| `amped` | [#16](https://github.com/bastiegag/amped/issues/16) | Low | Infrastructure | S |
| `amped` | [#17](https://github.com/bastiegag/amped/issues/17) | Medium | Documentation | M |

### Migration results

The supported issue-field-values `PUT` endpoint replaces all values on an
issue. Before each write, the existing values were retrieved and any unrelated
values were included in the replacement payload. After each write, the issue
and its field values were fetched again; the final response contained exactly
the approved Priority, Area, and Effort values on each issue. No unrelated
field values were present on these 17 issues.

| Repository | Issues updated | Changed values | Already-correct values retained | Failures |
| --- | ---: | ---: | ---: | ---: |
| `dwmc-client` | 1 | 2 | 1 | 0 |
| `dwmc-api` | 2 | 6 | 0 | 0 |
| `amped` | 14 | 34 | 8 | 0 |
| **Total** | **17** | **42** | **9** | **0** |

All **51** target field assignments (17 issues × 3 fields) were verified:
**42 changed or added**, **9 already correct**, **0 failed**, and **0 left
unassigned**. All 17 issues required an update because Effort had no prior
values; no issue was fully unchanged.

The assigned option names resolved to existing option IDs returned by the
post-write value reads:

| Field | Existing option | Option ID |
| --- | --- | ---: |
| Priority | High | `89555700` |
| Priority | Medium | `89555701` |
| Priority | Low | `89555702` |
| Area | Infrastructure | `89555753` |
| Area | Documentation | `89555758` |
| Area | Backend | `90681914` |
| Area | Design System | `90681915` |
| Area | Tooling | `90681916` |
| Effort | S | `90682024` |
| Effort | M | `90682025` |
| Effort | L | `90682026` |
| Effort | XL | `90682027` |

The issue-value endpoint accepts the existing field ID and option name; it
does not accept an option ID in the write payload. The read-back confirmed
that GitHub resolved each name to the existing option ID. The unused but
required options Urgent, Frontend, Product, and XS were verified in settings
and were not changed.

**Scope notes:** the Vercel route-refresh issue `dwmc-client#4` supports
Infrastructure. The API dependency and deployment-security issues align with
Backend and Infrastructure respectively. Amped issues `#7–#15` have empty
descriptions; their explicitly approved Area assignments were applied based
on their titles and project context, while their Effort values remain
preliminary estimates. No material conflict with the approved assignments
was found. Closed `amped#2` (Priority=High) was not modified.

Only issue field values were written. Issue types, labels, milestones,
assignees, relationships, Project status/Phase, views, and workflows were not
modified. No field definition or option was created, deleted, renamed, or
edited.

## API and permission limitations

The documented personal-account API is
[`GET /user/issue-fields`](https://docs.github.com/en/rest/users/issue-fields);
OAuth app and classic personal access tokens require `read:user` to list
definitions. The current CLI session still receives 403 for that endpoint;
the account configuration above was verified through the signed-in GitHub
Settings UI instead. No broader permission was requested. Creating or
updating definitions requires the `user` scope and was not attempted.

Issue values are available through
[`GET /repos/{owner}/{repo}/issues/{issue_number}/issue-field-values`](https://docs.github.com/en/rest/issues/issue-field-values).
Writing values requires push access and triggers notifications. The approved
migration used the documented `PUT` endpoint and preserved any unrelated
values read before each replacement. The 17 updated issues were verified
afterward. No manual assignment step remains for this migration; the
descriptionless Amped issues' Effort estimates may be refined by maintainers
later.
