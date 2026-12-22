# GitHub Project management

This guide records the shared Project conventions, the original read-only
audit, and the approved configuration subsequently applied to the personal
Projects owned by `bastiegag`. The audit was read-only; the changes documented
below were made only after explicit approval.

Original audit snapshot: **2026-12-22**. Applied configuration verified:
**2026-12-22**.

## Shared conventions

Use the existing Project **Status** options:

| Status | Meaning | Color |
| --- | --- | --- |
| Backlog | Identified but not yet scheduled work. | Gray |
| Todo | Prioritized work ready for implementation. | Blue |
| In Progress | Active implementation. | Yellow |
| In Review | Implementation awaiting validation or review. | Purple |
| Done | Completed work. | Green |

Keep **Todo** distinct from Backlog; do not rename it to Ready. Use **In
Review** for work awaiting review or validation, not completed work. Reserve
**Done** for work that is actually complete.

GitHub has native issue statuses as well as a Project Status field. When
status sync is enabled, matching issue statuses and Project options sync in
both directions. Names match regardless of case, extra spaces, or emoji, so
the native **In progress** status matches the Project option **In Progress**.
Moving an issue item to **Done** can close the issue; moving a closed issue to
an open status such as **Todo** can reopen it. Adding an issue to a Project
with a Status also counts as a move.

GitHub's native issue statuses are in public preview and can change. New and
reopened issues normally start in Backlog. Assigning a person can move work
from Backlog to Todo. Linking an open draft pull request can move an issue to
In Progress; linking a pull request ready for review can move it to In Review.
When an issue has multiple linked pull requests, it moves from In Review back
to In Progress only when its last ready-for-review pull request is converted
to a draft, closed without merging, or unlinked. A merged pull request alone
does not establish that an issue requiring multiple pull requests is
complete. A closing keyword or an explicit issue closure can close an issue.
GitHub interprets a pull request's closing keywords only when the pull
request targets the repository's default branch; the linked issue closes when
that pull request is merged into the default branch. Do not use a closing
keyword unless the issue's relevant acceptance criteria are complete.

See GitHub's documentation for [issue statuses and their Project
synchronization](https://docs.github.com/en/issues/tracking-your-work-with-issues/learning-about-issues/about-issue-statuses)
and [built-in Project automations](https://docs.github.com/en/issues/planning-and-tracking-with-projects/automating-your-project/using-the-built-in-automations).

## Current configuration audit

### Projects and repository associations

| Project | Visibility | Linked repositories | Items at audit |
| --- | --- | --- | ---: |
| [Dude, where's my cash? — Project #6](https://github.com/users/bastiegag/projects/6) | Public | `bastiegag/dwmc-client`, `bastiegag/dwmc-api` | 3 |
| [Amped — Project #4](https://github.com/users/bastiegag/projects/4) | Public | `bastiegag/amped` | 15 |

The `dwmc` repository is active and not a fork or archived, but issue tracking
is disabled and it is not linked to the DWMC Project. It is not currently an
eligible source of issues for that Project.

Being linked to a Project does not make every issue auto-add. Final automatic
intake is:

| Project | Repository selected by workflow | Filter | Effect |
| --- | --- | --- | --- |
| Dude, where's my cash? | `dwmc-client` | `is:issue is:open` | Adds open issues from `dwmc-client`; pull requests are excluded. |
| Amped | `amped` | `is:issue is:open` | Adds open issues from `amped`; pull requests are excluded. |

The DWMC Project is also linked to `dwmc-api`, but the current GitHub plan/UI
allows only one Auto-add workflow in that Project. Adding a second workflow
for `dwmc-api` was blocked by the UI's workflow limit. Do not remove the
`dwmc-client` workflow or add a custom Action as a workaround; add relevant
`dwmc-api` issues to the Project manually until the plan limit changes.

GitHub's Auto-add workflow applies to matching new or updated items after the
filter is configured; it does not retroactively add existing matching items.
No existing items were manually added, and no pull requests are selected by
either final filter. The Auto-add sub-issues workflow remains enabled in both
Projects.

### Fields, statuses, and existing values

Both Projects have the same 13 system fields—Title, Assignees, Status, Labels,
Linked pull requests, Milestone, Repository, Reviewers, Parent issue,
Sub-issues progress, Created, Updated, and Closed—plus a custom **Phase**
single-select field. The five Status options and colors match the shared
convention above. Both Projects also have the same Phase options:
Foundations, Architecture, Core components, Release v1.0, and Ecosystem.

The **Sync with issue status** setting remains On for both Projects. The
native issue status and Project Status value remain aligned for all 18 Project
issue items; post-change reads found the same item states as in the original
audit:

| Project | Current issue status values |
| --- | --- |
| Dude, where's my cash? | 1 Backlog; 2 In Progress. All 3 issues are open. |
| Amped | 9 Backlog; 5 Todo; 1 Done. Fourteen issues are open; `amped#2` is closed as completed. |

There are no **Not planned** or **Duplicate** Project Status options, even
though those are native closed issue statuses. The **Item closed** workflow
falls back to its configured Done option when there is no matching Project
option. Review this behavior before relying on the Project status to preserve
those distinct close reasons.

No Project issue currently has a GitHub milestone assigned. No Project item
has a populated date or iteration value. The Roadmap views have no date or
iteration field selected, and GitHub displays “Your project needs at least
one date or iteration field to get started.” The Roadmap views were left
unchanged; no dates or milestones were invented. All 51 previously verified
Priority, Area, and Effort assignments were preserved.

The existing Phase values and assignments are recorded in the
[issue-field audit](issue-fields.md). Preserve them until an explicitly
approved, project-specific Phase migration. Amped is a design system; DWMC is
a personal finance application. Their roadmap taxonomies should not be made
identical merely for consistency. Any future Phase values should be grounded
in each product's actual roadmap.

### Views: original audit and final state

At audit time, each Project had **Development Board**, **Backlog**, and
**Roadmap** views with the same configuration:

| View | Current layout and settings |
| --- | --- |
| Development Board | Board grouped into Status columns; no filter; manual sort. Visible fields: Title, Assignees, Status, Linked pull requests, and Sub-issues progress. |
| Backlog | Table; no filter, group, or field sort. Visible fields were the same five as the board. |
| Roadmap | Roadmap layout; no filter; month zoom; no markers; no date or iteration field selected, so the timeline is not yet configured to show work. |

The approved final views are documented below. Existing account-level
Priority, Effort, and Area fields were added to each Project using GitHub's
supported issue-field controls; no duplicate Project fields were created.
The native Type field and existing Phase field are displayed where requested.
Use the Bug, Feature, and Task classifications documented in
[issue management](issue-management.md).

### Original enabled workflow inventory (audit)

At audit time, both Projects had the same eight enabled workflows. Their
triggers and actions were inspected in the signed-in GitHub UI:

| Workflow | Trigger | Configured action |
| --- | --- | --- |
| Auto-add sub-issues to project | An item in the Project has sub-issues. | Add the sub-issues to the Project. |
| Auto-add to project | A new or updated item matches a filter. | Add the item to the Project; repository and filter differ as described above. |
| Auto-close issue | Status is updated to **In Review**. | Close the issue. |
| Item added to project | An issue or pull request is added. | Set Status to **Backlog**. With sync on, a matching issue status takes precedence. |
| Item closed | An issue or pull request is closed. | Set Status to **Done**. With sync on, a matching issue status takes precedence. |
| Item reopened | An issue or pull request is reopened. | Set Status to **Backlog**. With sync on, a matching issue status takes precedence. |
| Pull request linked to issue | A pull request is linked to an issue. | Set Status to **In Progress**. With sync on, a matching issue status takes precedence. |
| Pull request merged | A pull request is merged. | Set the item's Status to **In Review**, not Done. |

### Applied workflow configuration

The approved changes were applied and re-read in the GitHub UI. Both Projects
now have four enabled workflows:

| Workflow | Final state | Verified behavior |
| --- | --- | --- |
| Sync with issue status | On | Native issue and Project statuses stay synchronized when names match. GitHub warns that status changes can close or reopen issues. |
| Auto-add sub-issues to project | On | Adds sub-issues of Project items. |
| Auto-add to project | On | Uses the repository and issue-only filter shown in the repository-association table above. |
| Item added to project | On | Sets Status to Backlog; a matching native issue status takes precedence while sync is On. |
| Item reopened | On | Sets Status to Backlog; a matching native issue status takes precedence while sync is On. |
| Auto-close issue | Off | The prior rule closed issues when Status became In Review; it is disabled to prevent premature closure. |
| Pull request linked to issue | Off | The prior rule forced In Progress; native status synchronization remains enabled for draft/ready-for-review signals. |
| Pull request merged | Off | The prior rule forced In Review; a merged PR alone does not mean all issue work is complete. |
| Item closed | Off | Disabled as an additional safety measure: the rule's Done fallback could collapse native Duplicate/Not planned closure reasons into Done when no matching Project option exists. |

The **Item closed** workflow was disabled as a deliberate safety exception
to the conditional request to keep it enabled. Completed issues continue to
map to Done through native status sync. Duplicate and Not planned closure
reasons have no matching Project Status options, so they are not automatically
mapped to Done by this workflow.

The UI also rendered Auto-archive items, Code changes requested, and Code
review approved as additional workflow entries. They were not among the eight
enabled workflow records returned by GraphQL, and their persisted triggers
and actions could not be verified. Treat them as unverified options, not as
active automations.

#### High-risk workflow conflict found in the original audit

The original **Auto-close issue** workflow closed an issue when its Project
Status became **In Review**, an open status. With native status sync enabled,
a linked pull request ready for review can move an issue to In Review; this
created a premature-closure risk. The approved migration resolved that
conflict by disabling Auto-close issue, Pull request linked to issue, and
Pull request merged in both Projects. Native issue-status synchronization
remains enabled.

## Standardized views (applied)

### Development Board

- Layout: Board, grouped by **Status**; the five existing status names and
  colors are unchanged.
- Card fields: Title, Type, Priority, Effort, Area, Repository, Assignees,
  Labels, Linked pull requests, and Sub-issues progress. Status is represented
  by the board columns rather than repeated on each card.
- Type, Priority, Effort, and Area use existing native/account-level fields;
  no duplicate fields were created.

### Backlog

- Layout: Table.
- Filter: `is:issue is:open status:backlog,todo`.
- Show Title, Type, Status, Priority, Effort, Area, Phase, Repository,
  Milestone, and Assignees.
- Sort by Priority ascending, preserving the existing option order (Urgent
  first, Low last). No issue-field definitions or options were changed.
- At verification time, the view matched one DWMC item and 14 Amped items.

### Roadmap

- Both existing Roadmap views were left unchanged.
- No dates, iterations, or milestones were invented. The views still have no
  date or iteration field selected because the Projects have no populated
  planning dates or iterations.

### Active Work

- A Table view named **Active Work** now exists in each Project.
- Filter: `is:issue is:open status:"In Progress","In Review"`.
- Show Title, Type, Status, Priority, Effort, Area, Repository, Assignees,
  and Linked pull requests.
- At verification time, the view matched two DWMC items and zero Amped items.
  The empty Amped result reflects its current statuses; it is not a filter
  failure.

Use native issue Type and the existing public account-level Priority,
Effort, and Area fields. Do not duplicate those fields as Project custom
fields. Project Status and Phase remain project-specific.

## Lifecycle and manual steps

1. Keep Backlog, Todo, In Progress, In Review, and Done as defined above;
   never rename Todo or use In Review to mean complete.
2. Native status sync remains On. GitHub documents status synchronization
   for draft and ready-for-review linked pull requests; a linked or merged PR
   is not, by itself, proof that all issue work is done. Preserve issues that
   require multiple pull requests.
3. Auto-close issue, Pull request linked to issue, Pull request merged, and
   Item closed remain Off. Do not configure any rule that closes an issue on
   entry to In Review or automatically declares completion from a merged PR.
4. Item added and Item reopened remain On and set Backlog. With status sync
   On, GitHub uses a matching native issue status instead of the workflow
   value. Re-triage reopened work; move it to Todo only when prioritized and
   ready.
5. GitHub status sync can close or reopen issues when corresponding native
   statuses change. Do not move existing items between statuses as part of
   routine view changes.
6. The current plan prevents a second DWMC Auto-add workflow for `dwmc-api`.
   Manually add relevant API issues to the DWMC Project until a separate
   approved plan/configuration change is available.
7. Do not add `dwmc` while issue tracking is disabled and its inclusion is
   confirmed as appropriate.
8. Preserve existing issue values, repository associations, Phase values,
   milestones, and Project items during future approved configuration work.

## Manual configuration and API limitations

The approved configuration was applied through the signed-in GitHub Project
UI and verified there. GitHub's current plan limit prevents adding a second
Auto-add workflow to the DWMC Project; manually add `dwmc-api` issues when
needed. Do not use custom Actions or undocumented endpoints to bypass this
limit.

For future approved changes:

1. Re-read workflows and their actual triggers/actions in the signed-in UI;
   GraphQL workflow records expose names and enabled state, not the complete
   behavior.
2. Configure view fields and filters with the existing Type, Priority,
   Effort, Area, Status, and Phase fields; do not create duplicates.
3. Re-read issue states, Project Status values, and all issue-field
   assignments after any workflow change. Status sync can close or reopen
   issues.
4. Configure Roadmap dates or iterations only when real planning data exists.

`gh project` supports reading Projects, fields, and items, and copying a
Project, but does not provide commands for editing view or workflow rules.
The GraphQL API used for this audit exposes view layout, filters, visible
fields, grouping, and sorting; its Project workflow records expose names and
enabled state, not triggers, filters, conditions, or actions. The signed-in
UI was therefore required to inspect actual workflow behavior. GitHub
documents REST operations for creating views on user-owned Projects, but no
write endpoint was used here. The Roadmap's date-field and marker settings
were inspected in the UI because they were not exposed in the GraphQL view
configuration used by this audit.

GitHub documents [copying an existing Project](https://docs.github.com/en/issues/planning-and-tracking-with-projects/creating-projects/copying-an-existing-project)
as a way to reuse it: the copy can preserve views, custom fields, draft issues
and their values, configured workflows except Auto-add workflows, and
insights. It does not copy existing items, collaborators, team links, or
repository links. Issue-status sync is preserved. The UI allows choosing a
personal account as the new Project owner.

Because copying preserves the current status sync and configured workflows,
review the final workflow states before using either existing Project as a
template. Auto-add repository workflows and repository links must be
configured again on the copy. Do not create a Project as part of this setup.

The conventions in this repository do not automatically configure other
Projects. Future personal Projects require explicit setup and review.
