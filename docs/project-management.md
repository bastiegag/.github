# GitHub Project management

This guide records the shared Project conventions and a read-only audit of the
personal Projects owned by `bastiegag`. It proposes settings for future review;
it does not authorize or perform changes to Projects, views, workflows, issue
statuses, or Project items.

Audit snapshot: **2026-12-22**. No Project configuration was changed.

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

Being linked to a Project does not make every issue auto-add. Each Project has
one enabled **Auto-add to project** workflow:

| Project | Repository selected by workflow | Filter | Effect |
| --- | --- | --- | --- |
| Dude, where's my cash? | `dwmc-client` | `is:issue,pr is:open label:bug` | Adds open bug-labeled issues and pull requests from `dwmc-client`. It does not cover all client issues or `dwmc-api`. |
| Amped | `amped` | `is:issue is:open` | Adds open issues from `amped`; pull requests are excluded by this filter. The UI reported 14 existing matching issues. |

The DWMC Project is linked to `dwmc-api`, but its current auto-add workflow
does not select that repository. No automatic intake from `dwmc-api` was
verified. The Auto-add sub-issues workflow is also enabled in both Projects;
it adds sub-issues when an item already in the Project has sub-issues.

### Fields, statuses, and existing values

Both Projects have the same 13 system fields—Title, Assignees, Status, Labels,
Linked pull requests, Milestone, Repository, Reviewers, Parent issue,
Sub-issues progress, Created, Updated, and Closed—plus a custom **Phase**
single-select field. The five Status options and colors match the shared
convention above. Both Projects also have the same Phase options:
Foundations, Architecture, Core components, Release v1.0, and Ecosystem.

The **Sync with issue status** setting is On for both Projects. The native
issue status and Project Status value were semantically aligned for all 18
Project issue items at audit time:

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
one date or iteration field to get started.” No dates or milestones were
invented.

The existing Phase values and assignments are recorded in the
[issue-field audit](issue-fields.md). Preserve them until an explicitly
approved, project-specific Phase migration. Amped is a design system; DWMC is
a personal finance application. Their roadmap taxonomies should not be made
identical merely for consistency. Any future Phase values should be grounded
in each product's actual roadmap.

### Existing views

Each Project has **Development Board**, **Backlog**, and **Roadmap** views.
The same view configuration was found in both Projects.

| View | Current layout and settings |
| --- | --- |
| Development Board | Board grouped into Status columns; no filter; manual sort. Visible fields: Title, Assignees, Status, Linked pull requests, and Sub-issues progress. |
| Backlog | Table; no filter, group, or field sort. Visible fields are the same five as the board. It currently shows all Project items, not just open Backlog/Todo issues. |
| Roadmap | Roadmap layout; no filter; month zoom; no markers; no date or iteration field selected, so the timeline is not yet configured to show work. |

Neither Project currently has an **Active Work** view. Current visible fields do
not include Type, Priority, Effort, Area, Repository, Labels, Phase, or
Milestone. The UI offers **Type** as a selectable view field and offers
quick-add controls for the existing account-level **Priority**, **Effort**, and
**Area** fields. Those controls can expose the existing fields; they do not
justify creating duplicate Project custom fields. No field was added during
this audit. Use the Bug, Feature, and Task classifications documented in
[issue management](issue-management.md).

### Enabled workflow inventory

Both Projects have the same eight enabled workflows. Their actual triggers
and actions were inspected in the signed-in GitHub UI:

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

The UI also rendered Auto-archive items, Code changes requested, and Code
review approved as additional workflow entries. They were not among the eight
enabled workflow records returned by GraphQL, and their persisted triggers
and actions could not be verified. Treat them as unverified options, not as
active automations.

#### High-risk workflow conflict

The enabled **Auto-close issue** workflow closes an issue when its Project
Status becomes **In Review**. In Review is an open status, not a completion
status. Both Projects also have issue-status sync enabled, and GitHub can move
an issue to In Review when a linked pull request becomes ready for review.
This creates a risk that work awaiting review is closed prematurely. The
separate Pull request merged workflow sets an item's status to In Review; it
does not itself set the issue to Done, but it does not make the Auto-close
rule safe.

Do not treat this configuration as the recommended lifecycle. Review and
correct the Auto-close rule only through a separate, explicitly approved
configuration change. Confirm the interaction between the rule and
status-sync events before enabling or changing automated status transitions.
No workflow was changed in this audit.

## Proposed standard views

These are proposals only. Apply them only after explicit approval and after
reviewing the Auto-close conflict above.

### Development Board

- Layout: Board, with columns grouped by **Status**.
- Keep Title and Status visible.
- Show Type, Priority, Effort, Area, Repository, Assignees, and Labels where
  the card layout supports them.
- Retain useful existing metadata such as Linked pull requests and
  Sub-issues progress.

### Backlog

- Layout: Table.
- Filter to open issues in Backlog or Todo, for example
  `is:issue is:open status:backlog,todo`.
- Show Title, Type, Status, Priority, Effort, Area, Phase, Repository,
  Milestone, and Assignees.
- Sort by Priority, then by useful project planning fields such as Phase,
  Effort, or Milestone. Respect the existing Priority option order; do not
  change field definitions or options as part of view configuration.

### Roadmap

- Preserve the Roadmap layout and any useful project-specific configuration.
- Select date or iteration fields only when they represent real planning
  data. Use actual milestones, dates, and project-specific phases; do not
  invent them.
- Current Projects have no milestone assignments or populated date/iteration
  values, so first review source data with the maintainer. Do not create or
  assign dates as part of this proposal.

### Active Work

- Add a Table view filtered to open issues in In Progress or In Review, for
  example `is:issue is:open status:"In progress","In review"`.
- Show Title, Type, Status, Priority, Effort, Area, Repository, Assignees,
  and Linked pull requests. Labels may be included where useful.
- Validate the filter in the Project UI before saving it.

Use native issue Type and the existing public account-level Priority,
Effort, and Area fields. Do not duplicate those fields as Project custom
fields. Project Status and Phase remain project-specific.

## Proposed lifecycle and workflow review

1. Keep Backlog, Todo, In Progress, In Review, and Done as defined above;
   never rename Todo or use In Review to mean complete.
2. Let native issue statuses distinguish draft pull requests (In Progress)
   from pull requests ready for review (In Review). A linked or merged PR is
   not, by itself, proof that all issue work is done.
3. Before any lifecycle automation is changed, resolve the existing
   Auto-close-on-In-Review rule. A separate approval is required.
4. The current Item reopened workflow sets Backlog. Re-triage reopened work
   there, then move it to Todo only when it is again prioritized and ready.
   There is no verified Project workflow that detects arbitrary development
   activity; use a manual In Progress transition or a supported native status
   trigger such as a linked draft pull request.
5. Keep issue closure tied to actual completion. Reopening should return work
   to an open status, normally Backlog or Todo according to whether it is
   ready to resume.
6. Add an auto-add workflow for `dwmc-api` if that repository's issues should
   enter the DWMC Project automatically. Review whether the `dwmc-client`
   `label:bug` restriction is intentional before broadening it. Keep Amped's
   current issue-only filter unless pull requests should also be added.
7. Do not add `dwmc` until issue tracking is enabled and its inclusion is
   confirmed as appropriate.
8. Preserve existing issue values, repository associations, Phase values,
   milestones, and Project items during any approved configuration work.

## Manual configuration and API limitations

For an approved change, use the signed-in Project UI to review the workflow
and view settings before saving. In particular:

1. Review the Auto-close issue workflow in both Projects and resolve its
   In Review trigger first.
2. Configure view fields and filters using existing Type, Priority, Effort,
   Area, Status, and Phase fields; do not create duplicates.
3. Configure the Roadmap only after confirming real date or iteration data.
4. Review the repository selected by each Auto-add workflow and add a
   separate workflow for each additional repository that should be covered.
5. Re-read issue states, Project Status values, and all field assignments
   after any approved changes. Status sync can close or reopen issues.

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
review the Auto-close-on-In-Review rule before using either existing Project
as a template. Auto-add repository workflows and repository links must be
configured again on the copy. Do not create a Project as part of this audit.

The conventions in this repository do not automatically configure other
Projects. Future personal Projects require explicit setup and review.
