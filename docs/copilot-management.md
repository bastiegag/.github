# Copilot instruction management

This guide describes the shared, technology-independent instructions in
[`config/copilot-common.md`](../config/copilot-common.md), the repository
audit, and the opt-in synchronizer. Repository-specific architecture,
commands, and validation rules remain in each repository.

## Instruction architecture

`config/copilot-common.md` is the canonical shared source. It covers general
engineering, security, accessibility, testing, documentation, Git, issues,
pull requests, Projects, and completion reports.

Each adopted repository receives a managed section in
`.github/copilot-instructions.md`:

```markdown
<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->
...content generated from config/copilot-common.md...
<!-- END SHARED COPILOT INSTRUCTIONS -->
```

Only the content between these exact, standalone markers is managed. All
content outside the markers remains repository-specific. If no markers exist,
the synchronizer inserts a shared section after the existing content; it
does not remove or rewrite the existing instructions. Update shared guidance
in `config/copilot-common.md`, not in individual managed sections. Do not
manually remove or duplicate markers.

The public `.github` repository does **not** make Copilot instructions
automatically available in other repositories. GitHub's default community
health file inheritance is for its documented community files; Copilot
instructions require repository-level adoption. The shared Issue Forms and
pull request template use the community health file mechanism, but this
instruction system is explicit synchronization.

## Opt-in repository scope

Synchronization eligibility is controlled by
[`config/copilot-repositories.yml`](../config/copilot-repositories.yml), not
by repository activity. Only these five repositories are opted in:

- `bastiegag/.github`
- `bastiegag/amped`
- `bastiegag/dwmc-api`
- `bastiegag/dwmc-client`
- `bastiegag/portfolio`

The script still discovers repositories with paginated GitHub CLI requests
so it can report exclusions, but `--all` only synchronizes allowlisted
repositories. `--repo` applies the same allowlist check. Non-allowlisted
repositories are excluded by default. Existing safeguards also exclude
archived repositories, forks, legacy names, and repositories outside the
`bastiegag` owner scope.

Add a future repository to the allowlist through a reviewed change before
using either synchronization mode. Mike Farah `yq` v4 validates the
configuration; an invalid or missing allowlist stops the script before any
GitHub mutation. This allowlist is specific to Copilot instructions and does
not affect `scripts/sync-labels.sh`.

## Historical repository audit

The original read-only audit covered nine then-active, non-forked personal
repositories before the allowlist was established. The repository tree audit
found no `AGENTS.md` files or path-specific
`.github/instructions/**/*.instructions.md` files. The existing instruction
file sizes below are the initial audit baseline, before the shared section
was added to this central repository.

| Repository | Existing repository-wide instructions | Repository-specific guidance |
| --- | --- | --- |
| `.github` | Yes; 6,539 bytes, 56 lines | Shared GitHub conventions and Project/issue/PR workflows. |
| `amped` | Yes; 1,814 bytes, 12 lines | Component library conventions, accessibility, workspace checks, builds, and manual validation. |
| `bastiegag` | No | None found. |
| `dwmc` | No | Issue tracking is disabled; no repository-wide Copilot instructions found. The repository is now archived. |
| `dwmc-api` | Yes; 5,492 bytes, 86 lines | Backend boundaries, database migration safety, cross-repository alignment, tests, and documentation. |
| `dwmc-client` | Yes; 3,800 bytes, 74 lines | Frontend architecture, API/state ownership, accessibility, tests, and `npm run validate`. |
| `formtastic` | No | None found. |
| `portfolio` | Yes; 11,860 bytes, 294 lines | Extensive repository-specific implementation and validation guidance. |
| `sushikiriz` | No | None found. |

`dwmc-api-legacy` and `dwmc-client-legacy` are archived and excluded. Their
legacy instructions are not candidates for synchronization.

The initial, unrestricted rollout dry-run covered all nine then-active
repositories. This is historical; the current allowlist and current dry-run
are recorded below.

| Repository | Proposed action | Proposed file size |
| --- | --- | ---: |
| `.github` | Unchanged; managed section already matches | 10,852 bytes / 117 lines |
| `amped` | Insert managed section | 5,577 bytes / 64 lines |
| `bastiegag` | Create instructions file | 3,762 bytes / 51 lines |
| `dwmc` | Create instructions file | 3,762 bytes / 51 lines |
| `dwmc-api` | Insert managed section | 9,255 bytes / 138 lines |
| `dwmc-client` | Insert managed section | 7,563 bytes / 126 lines |
| `formtastic` | Create instructions file | 3,762 bytes / 51 lines |
| `portfolio` | Insert managed section | 15,623 bytes / 346 lines |
| `sushikiriz` | Create instructions file | 3,762 bytes / 51 lines |

The shared source is 3,678 bytes and 49 lines. The dry-run reported eight
proposed changes, one unchanged repository, zero skipped repositories, two
exclusions, zero recognized conflicts, and zero API errors. It found no exact
duplicate shared instruction lines and no matches for its known
high-risk conflict patterns. These scans are heuristic and do not prove that
all semantic conflicts or duplication are absent. Manual review found
repository-specific validation and architecture requirements that must stay
local; general principles may overlap, but no repository-specific content
should be removed as part of this adoption.

## Rollout and pull request status

The original rollout prepared eight PRs before the explicit allowlist was
introduced. The four opted-in repository PRs have since merged. This scope
refinement did not merge any PRs:

| Repository | PR | Current state | Scope action |
| --- | --- | --- | --- |
| `amped` | [#18](https://github.com/bastiegag/amped/pull/18) | Merged | Preserved; repository remains opted in. |
| `bastiegag` | [#1](https://github.com/bastiegag/bastiegag/pull/1) | Closed, unmerged | Closed with an out-of-scope explanation; branch was not deleted. |
| `dwmc` | [#16](https://github.com/bastiegag/dwmc/pull/16) | Open, unmerged | Repository is now archived/read-only. GitHub rejected both the close and comment operations; no branch was deleted. |
| `dwmc-api` | [#9](https://github.com/bastiegag/dwmc-api/pull/9) | Merged | Preserved; repository remains opted in. |
| `dwmc-client` | [#6](https://github.com/bastiegag/dwmc-client/pull/6) | Merged | Preserved; repository remains opted in. |
| `formtastic` | [#3](https://github.com/bastiegag/formtastic/pull/3) | Closed, unmerged | Closed with an out-of-scope explanation; branch was not deleted. |
| `portfolio` | [#3](https://github.com/bastiegag/portfolio/pull/3) | Merged | Preserved; repository remains opted in. |
| `sushikiriz` | [#2](https://github.com/bastiegag/sushikiriz/pull/2) | Closed, unmerged | Closed with an out-of-scope explanation; branch was not deleted. |

`dwmc#16` remains an out-of-scope open PR solely because GitHub prevents
writes to the archived repository. No merge or cleanup was attempted. If
closure remains necessary, it requires a separately approved action after
GitHub permits repository writes. The allowlist does not include `dwmc`.

The fresh allowlist-scoped live dry-run reports:

| Eligible repository | Default-branch result |
| --- | --- |
| `.github` | Unchanged; managed content exactly matches the source. |
| `amped` | Unchanged; source text matches, preserving existing boundary blank-line formatting. |
| `dwmc-api` | Unchanged; source text matches, preserving existing boundary blank-line formatting. |
| `dwmc-client` | Unchanged; source text matches, preserving existing boundary blank-line formatting. |
| `portfolio` | Unchanged; managed content exactly matches the source. |

**Current totals:** 5 eligible, 5 unchanged, 0 proposed, 0 skipped, 0
recognized conflicts, and 0 API errors. Six discovered repositories were
excluded: four because they are not opted in (including archived `dwmc`), and
two archived legacy repositories. No Copilot instruction changes are pending
on the five eligible default branches.

Boundary-only blank lines inside an existing valid managed section do not
cause formatting-only updates. The synchronizer compares the managed text
after trimming blank lines at the section boundaries and confirms unmanaged
content is unchanged. This preserves existing merged instructions while
still detecting substantive differences from `config/copilot-common.md`.

## Synchronization

Requirements:

- Bash 3.2 or newer (the macOS system Bash is supported).
- GitHub CLI (`gh`), authenticated as `bastiegag`.
- Mike Farah `yq` version 4.x to validate and read the repository allowlist.
- Standard macOS or Linux utilities: `awk`, `grep`, `sed`, `wc`, `base64`,
  `tr`, `tail`, `od`, `mktemp`, `cmp`, `cp`, `cat`, and `dirname`.

`yq` v4 is already required by the shared label tooling; no additional
dependency is introduced.

Preview all eligible repositories or one repository:

```sh
./scripts/sync-copilot-instructions.sh --all --dry-run
./scripts/sync-copilot-instructions.sh --repo bastiegag/dwmc-client --dry-run
```

Dry-run is the default. It reads repository metadata and instruction files,
reports proposed sizes and actions, and never creates branches or pull
requests. Repository discovery uses paginated GitHub CLI requests. The
allowlist is applied in both modes; non-opted-in repositories are reported as
excluded. Archived repositories, forks, legacy names, and repositories
outside the `bastiegag` owner scope remain excluded as well. A direct
`--repo` request does not override the allowlist.

Only after reviewing and explicitly approving the report may maintainers
prepare changes:

```sh
./scripts/sync-copilot-instructions.sh --repo OWNER/REPOSITORY --apply
./scripts/sync-copilot-instructions.sh --all --apply
```

Apply mode only processes opted-in repositories. It creates a dedicated
`copilot/sync-shared-instructions` branch from the repository's default
branch, updates only `.github/copilot-instructions.md`, and opens a reviewable
pull request. It never writes to the default branch, merges a pull request,
force-pushes, overwrites an existing branch, or changes other files. If the
branch already exists, the repository is skipped. Review and merge the
resulting pull request using the target repository's normal rules. If an
update or PR creation fails after branch creation, the script reports the
failure and leaves the branch for manual inspection; it does not clean up
remote branches automatically.

Previewing requires GitHub CLI authentication and read access to repository
metadata and contents. Applying requires the permissions needed to create a
branch, edit repository contents, and open a pull request in each selected
repository. The script does not request broader permissions or print
credentials.

### Preservation and conflict handling

- Missing files receive a managed section; existing unmarked files retain
  their content and receive the shared section after it.
- A well-formed managed section is replaced in place. Unmanaged content is
  preserved.
- Exact duplicate shared lines in unmanaged content are reported, not
  removed.
- Known high-risk contradictory phrases are reported for manual review and
  prevent apply for that repository. The scanner is deliberately
  conservative and heuristic; maintainers must review the full proposed
  change.
- Malformed, duplicate, or out-of-order markers are skipped without changes.
  Existing files with carriage returns or no final newline are also skipped
  rather than normalized.
- API failures are reported and make the overall command return nonzero.
- The script never deletes or renames instructions, edits `AGENTS.md` or
  path-specific instruction files, or creates repositories.
- No shared content is silently truncated. The report shows the current,
  proposed, and shared byte and line counts.

## Copilot instruction mechanisms and precedence

GitHub documents repository-wide instructions in
`.github/copilot-instructions.md`, path-specific instructions in
`.github/instructions/**/*.instructions.md`, and agent instruction files
such as `AGENTS.md`, `CLAUDE.md`, and `GEMINI.md`. These mechanisms are not
supported uniformly across Copilot clients and features. Check GitHub's
[current support matrix](https://docs.github.com/en/copilot/reference/custom-instructions-support)
for the target Copilot surface.

For Copilot Chat on GitHub.com, GitHub documents personal instructions above
repository instructions; applicable path-specific instructions above
repository-wide instructions; and agent instructions below repository-wide
instructions. Other clients and features may combine applicable files
without a general precedence order. Avoid conflicting rules and keep shared
instructions short, self-contained, and broadly applicable. GitHub's
documentation does not specify a universal hard size limit; the
synchronizer reports sizes and never truncates content.

Repository-specific instructions remain authoritative for project
architecture, local conventions, and validation commands. Do not copy
repository-only commands or implementation details into the shared source.
Prompt files are task-specific and user-invoked; they are not a replacement
for broadly applicable repository instructions.

## Future repositories and safe customization

For a new personal repository:

1. Create the repository independently and add any necessary local
   architecture, security, and validation guidance.
2. Explicitly add `OWNER/REPOSITORY` to
   `config/copilot-repositories.yml` in a reviewed change. Do not rely on
   activity or `--repo` to opt it in.
3. Run the single-repository dry-run and inspect the complete report.
4. Obtain explicit approval before using `--apply`.
5. Review the generated pull request, especially its managed section and
   interaction with local guidance, before merging.
6. Keep later repository-specific additions outside the managed markers.

Do not delete or rewrite local instructions simply because they overlap with
the shared guidance. Propose cleanup separately and review it with the
repository owner. No such cleanup was part of this synchronization work. Do
not edit path-specific instructions or agent instruction files through this
synchronizer.

## Validation

Run the portable shell checks and mocked GitHub CLI scenarios with:

```sh
bash -n scripts/sync-copilot-instructions.sh tests/sync-copilot-instructions.test.sh
bash tests/sync-copilot-instructions.test.sh
```

The tests cover the canonical allowlist, allowlisted and non-allowlisted
repositories in both modes, new repositories excluded by default, archive,
fork, and legacy exclusions, missing and invalid configuration, create,
insert, update, and unchanged behavior, malformed markers, managed-content
preservation, conflict isolation, dry-run safety, branch collision safety,
mocked apply behavior, and API failures. A real `--all --dry-run` should be
reviewed before any synchronization is approved.

## References

- [GitHub: Custom instructions for Copilot](https://docs.github.com/en/copilot/concepts/prompting-and-context/custom-instructions)
- [GitHub: Support for different types of custom instructions](https://docs.github.com/en/copilot/reference/custom-instructions-support)
- [GitHub: Default community health files](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file)
