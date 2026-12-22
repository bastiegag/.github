# Pull request management

This guide describes the shared pull request template and conventions for
personal repositories owned by `bastiegag`. Repository-specific commands and
validation requirements remain in each repository's documentation and
Copilot instructions.

## Shared template

GitHub uses
[`.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) as
the default pull request body template. It asks for a summary, related issues,
changes, validation results, screenshots when useful, and an unchecked
completion checklist. HTML comments provide guidance without cluttering the
submitted description. No checklist item is pre-checked.

The template contains no repository-specific commands, branch names,
assignees, milestones, Project IDs, or phases. Its location is separate from
the shared [Issue Forms](../.github/ISSUE_TEMPLATE/bug.yml); it does not
change issue template behavior.

## Titles, scope, and description

- Use a concise, descriptive title that communicates the change.
- Keep each pull request focused on a coherent change.
- Explain the purpose, user or system impact, and relevant architectural or
  behavioral changes.
- Link related issues when applicable.
- Include known limitations and remaining work.
- Document breaking changes, compatibility impact, and migration requirements.
- Use repository-specific documentation for required commands and release
  checks; do not copy those commands into this shared template.

## Validation and screenshots

List the validation checks actually run and their results. Clearly identify
checks that were not run, were skipped, or could not be completed. Never
report a test or check as passing unless it was executed and passed. Include
manual verification where relevant, and describe any validation that remains.

For significant visual changes, include useful before-and-after screenshots
or a recording. Consider accessibility, responsive layouts, and relevant
browser states where they apply. Keep all checklist items unchecked until
there is evidence to support checking them.

## Issue linking and closure

Use a closing keyword such as `Closes #123` only when this pull request
completes all relevant acceptance criteria and is intended to close the
issue. Preserve issues that require additional pull requests; linking or
merging one pull request does not by itself prove the whole issue is done.

GitHub interprets closing keywords only when the pull request targets the
repository's **default branch**. The linked issue closes when that pull
request is merged into the default branch. If a pull request targets another
branch, its closing keywords are ignored. For a cross-repository issue, use
the full `OWNER/REPOSITORY#NUMBER` reference. See GitHub's documentation on
[linking a pull request to an issue](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue).

## Drafts, review, and Project lifecycle

Use a draft pull request while implementation is incomplete or not ready for
review. Mark it ready only when its scope, description, and validation status
are clear and it is appropriate for review.

Follow the existing [Project lifecycle](project-management.md):

- A linked draft pull request may move its issue to **In Progress**.
- A linked pull request ready for review may move its issue to **In Review**.
- **In Review** is not completion. No workflow should close an issue merely
  because it enters that status.
- Merging a pull request does not necessarily complete the issue. Retain
  issues that need other pull requests or have unsatisfied acceptance
  criteria.
- Use a closing keyword only when the issue is fully complete and the pull
  request targets the repository's default branch.

Native issue-status synchronization remains enabled in Projects #6 and #4;
the risky Auto-close issue workflow is disabled. See the Project management
guide for the verified workflow configuration and limitations.

## Template inheritance and repository audit

GitHub's [default community health file mechanism](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file)
uses files from the public `bastiegag/.github` repository for owned
repositories that do not provide their own file of that type, regardless of
destination visibility. For pull-request templates, GitHub supports the
`.github` folder, repository root, and `docs` folder. A local pull-request
template takes precedence over the shared default; repositories may also
define multiple templates in a `PULL_REQUEST_TEMPLATE` directory. Do not
remove or replace local templates without separate approval. See GitHub's
[pull-request template documentation](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/creating-a-pull-request-template-for-your-repository).

Read-only audit performed **2026-12-22**. Scope: active, non-fork personal
repositories owned by `bastiegag`:

- Public: `.github`, `amped`, `bastiegag`, `dwmc-api`, and `dwmc-client`.
- Private: `dwmc`, `formtastic`, `portfolio`, and `sushikiriz`.

No single or multiple repository-local pull-request templates were found in
the supported locations in these nine repositories, so none currently
overrides the shared default. The archived `dwmc-api-legacy` and
`dwmc-client-legacy` repositories were excluded. No forks or external
repositories were included.

### Existing repository-specific guidance

- **`dwmc-client`:** Its Copilot instructions and development/testing guides
  require focused changes, repository-specific validation, and
  `npm run validate` before opening a pull request. Its development guide
  also requests Conventional Commit messages.
- **`dwmc-api`:** Its Copilot instructions require cross-repository changes
  to stay aligned with the client, follow documented architecture, and update
  relevant tests and documentation. Its development and testing guides
  define the applicable checks.
- **`amped`:** Its contributing guide requires focused changes and `pnpm
  check` before review, and asks for public behavior, manual accessibility
  results, and unverified cases to be documented. Its Copilot instructions
  and testing guide define additional accessibility and build checks.
- **`portfolio`:** Its repository-specific Copilot instructions contain
  project-specific build and validation requirements. Follow them rather
  than substituting commands in this shared template.
- **Other audited repositories:** No repository-local pull-request template
  was found. The audit did not identify a separate PR-specific Copilot
  instruction file in `bastiegag`, `dwmc`, `formtastic`, or `sushikiriz`.

The above local requirements are intentionally not duplicated in the shared
template. The instructions in this `.github` repository are scoped to this
repository and are not automatically inherited by other repositories.

## Copilot usage

When preparing a pull request, Copilot should:

1. Inspect the actual branch diff, including staged and unstaged changes.
2. Identify relevant issues and whether any issue is fully complete.
3. Summarize the changes accurately, including relevant architectural or
   behavioral impact.
4. Report validation commands that were run and their actual results.
5. Identify checks not run, known limitations, and remaining work.
6. Include screenshots or recordings when visual changes warrant them.
7. Use a closing keyword only when all relevant acceptance criteria are met,
   closure is intended, and the PR targets the repository's default branch.
8. Leave checklist items unchecked unless the diff or validation provides
   evidence that they are complete.
9. Use a draft PR while implementation is incomplete; mark ready for review
   only when appropriate.
10. Follow the target repository's own documentation and Copilot
    instructions.

Do not assume these instructions are inherited by other repositories.

## Limitations and verification

GitHub's API does not provide a documented operation for determining whether
a particular repository is using an inherited pull-request template. A
read-only UI check was attempted after publication on **2026-12-22** for
`dwmc-client`, `dwmc-api`, `amped`, and `portfolio`. The create-PR pages for
`dwmc-client` and `dwmc-api` required a branch comparison; their available
non-default branches were already associated with existing pull requests.
`amped` and `portfolio` had only their `main` branch, so GitHub disabled PR
creation while comparing `main` to itself. The template body was therefore
not shown in a new PR composer for these repositories. No branches or pull
requests were created, and no existing pull requests were changed.

The documented inheritance rules and the absence of local templates indicate
that these repositories should use the shared default, but UI availability
could not be independently confirmed without a new comparison branch. When a
normal feature branch is available, verify the composer without submitting a
pull request.
