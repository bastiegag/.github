# Label management

## Source of truth and synchronization

[`config/labels.yml`](../config/labels.yml) defines the shared labels. GitHub does **not** automatically inherit repository labels from a personal or organization `.github` repository. Run [`scripts/sync-labels.sh`](../scripts/sync-labels.sh) to apply the shared configuration to repositories explicitly.

Repository-specific labels are supported. Any label absent from the shared configuration is reported as `[PRESERVE]` and left untouched. Existing label assignments on issues and pull requests are also left untouched.

## Requirements and permissions

Install GitHub CLI (`gh`) and Mike Farah `yq` version **4.x**, then authenticate:

```sh
gh auth login
gh auth status
yq --version
```

The preview needs access to repository metadata and labels. Applying requires permission to create and edit labels in the selected repositories. The script uses GitHub CLI and does not ask for elevated permissions, print credentials, or store authentication tokens.

## Preview and apply

Always inspect a dry-run first. Dry-run is the default, so omitting `--dry-run` is still read-only:

```sh
./scripts/sync-labels.sh --all --dry-run
./scripts/sync-labels.sh --repo bastiegag/dwmc-client --dry-run
./scripts/sync-labels.sh --repo bastiegag/dwmc-client
```

After reviewing the proposed creates and updates, opt in explicitly:

```sh
./scripts/sync-labels.sh --repo bastiegag/dwmc-client --apply
./scripts/sync-labels.sh --all --apply
```

The script reports each repository, each create/update/unchanged/preserve action, per-repository totals, and a global summary for `--all`. API and permission failures are reported and make the process exit non-zero. A failed operation does not stop synchronization of other eligible repositories.

To initialize labels for a new repository, create it separately, then use `--repo OWNER/REPOSITORY --dry-run` and, after review, `--apply`. Only repositories owned by `bastiegag` are eligible. Synchronization never creates repositories.

## Discovery and eligibility

`--all` uses `gh repo list bastiegag --limit 1000`, which paginates through the account's repositories. Archived repositories, forks, and names ending in `-legacy` are excluded with a reason. The owner is checked against GitHub repository metadata before labels are read or changed. External-owner repositories are not eligible.

Examples such as `dwmc-client`, `dwmc-api`, `dwmc`, and `amped` are not assumed to exist. The script operates only on repositories returned by GitHub or explicitly selected and verified.

## Adding or changing a shared label

Edit the entry in `config/labels.yml` with a name, six hexadecimal color characters (no leading `#`), and a non-empty description. Keep custom names lowercase. Check for an existing shared label before adding one, and do not use labels to duplicate native issue types, issue fields, milestones, or project statuses.

Preview affected repositories and review the report before applying. A color or description change updates that shared label in eligible repositories. A new name creates a new label; removing a name from the YAML does **not** delete the existing repository label.

## Safety guarantees

The script:

- Defaults to dry-run and never writes unless `--apply` is passed.
- Creates missing shared labels and updates only their colors/descriptions.
- Skips labels already matching the configuration.
- Never deletes or renames labels, or removes labels from issues or pull requests.
- Preserves labels not in the shared configuration, including labels used by Dependabot, GitHub Actions, release tooling, and repository-specific workflows.
- Does not modify issue types, issue fields, milestones, project statuses, workflows, integrations, or repository settings.
- Never creates repositories.

Deletion and renaming are separate migration tasks and require explicit approval.

## Native metadata and migrations

Use native GitHub metadata for issue type, priority, area, effort, status, and milestone where those features are available, and native closure reasons when closing issues. The shared label list should not duplicate those issue fields or closure reasons. Issue metadata does not replace labels used on pull requests. Existing labels that overlap with native metadata are **not** automatically changed or removed; they remain untouched until a separate migration is approved.

Before any approved migration, inventory where the old labels are used, decide how each maps to native metadata, review automations and integrations that depend on the names, and agree on a rollout for existing issues and pull requests. Carry out any label deletion or rename only in a separately reviewed, explicitly approved migration—not through this synchronization script.

The read-only audit and the separately approved retirement of `bug` and
`enhancement` from the five opted-in repositories are recorded in
[`label-migration.md`](label-migration.md). Native Bug replaces the former
`bug` label. Native Feature or Task replaces `enhancement`, according to the
issue's scope. Ten definitions and seven assignments were removed; all other
labels and assignments were verified unchanged. `duplicate` and `wontfix`
remain in the canonical configuration and repositories pending a separate
review and explicit approval. The normal synchronizer does not delete labels.

## Limitations

- GitHub label sets are repository-scoped; there is no automatic inheritance from this repository.
- The script manages only name-matched shared labels' colors and descriptions, and creation of missing shared labels. It intentionally does not reconcile removals or renames.
- `--all` is limited to repositories visible to the authenticated account and the GitHub CLI's supported 1,000-repository listing limit.
- Repository-level write permissions are required for `--apply`; permission and API failures are reported, but the script does not retry transient failures.
- Copilot instructions stored here apply to this repository only. Adoption in other repositories requires an explicit supported distribution mechanism.
