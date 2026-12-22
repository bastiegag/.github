#!/usr/bin/env bash

set -u

OWNER="bastiegag"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
COMMON_FILE="$SCRIPT_DIR/../config/copilot-common.md"
ALLOWLIST_FILE="$SCRIPT_DIR/../config/copilot-repositories.yml"
INSTRUCTIONS_PATH=".github/copilot-instructions.md"
BEGIN_MARKER="<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->"
END_MARKER="<!-- END SHARED COPILOT INSTRUCTIONS -->"
APPLY_BRANCH="copilot/sync-shared-instructions"
APPLY=0
TARGET_MODE=""
TARGET_REPO=""
TOTAL_ELIGIBLE=0
TOTAL_PROPOSED=0
TOTAL_UNCHANGED=0
TOTAL_SKIPPED=0
TOTAL_EXCLUDED=0
TOTAL_CONFLICTS=0
CURRENT_REPO_CONFLICTS=0
TOTAL_ERRORS=0
TOTAL_PRS=0

usage() {
  cat <<'USAGE'
Usage:
  sync-copilot-instructions.sh --all [--dry-run | --apply]
  sync-copilot-instructions.sh --repo OWNER/REPOSITORY [--dry-run | --apply]
  sync-copilot-instructions.sh --help

Dry-run is the default. --apply creates a dedicated branch and a reviewable
pull request; it never writes directly to a repository's default branch.
USAGE
}

error() {
  printf 'Error: %s\n' "$*" >&2
  exit 2
}

if [ "$#" -eq 1 ] && [ "$1" = "--help" ]; then
  usage
  exit 0
fi

ACTION_SET=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --all)
      [ -z "$TARGET_MODE" ] || error "--all and --repo cannot be combined or repeated"
      TARGET_MODE="all"
      shift
      ;;
    --repo)
      [ -z "$TARGET_MODE" ] || error "--all and --repo cannot be combined or repeated"
      [ "$#" -ge 2 ] || error "--repo requires OWNER/REPOSITORY"
      TARGET_MODE="repo"
      TARGET_REPO="$2"
      shift 2
      ;;
    --dry-run)
      [ "$ACTION_SET" -eq 0 ] || error "Specify only one of --dry-run and --apply"
      ACTION_SET=1
      APPLY=0
      shift
      ;;
    --apply)
      [ "$ACTION_SET" -eq 0 ] || error "Specify only one of --dry-run and --apply"
      ACTION_SET=1
      APPLY=1
      shift
      ;;
    --help)
      error "--help cannot be combined with other arguments"
      ;;
    *)
      error "Unknown argument: $1"
      ;;
  esac
done

[ -n "$TARGET_MODE" ] || error "Specify --all or --repo OWNER/REPOSITORY"

if [ "$TARGET_MODE" = "repo" ]; then
  case "$TARGET_REPO" in
    "$OWNER"/*) ;;
    *) error "Repository must be owned by $OWNER: $TARGET_REPO" ;;
  esac
  REPO_NAME="${TARGET_REPO#*/}"
  case "$REPO_NAME" in
    ""|*/*) error "Invalid repository name: $TARGET_REPO" ;;
  esac
fi

for command_name in gh yq awk grep sed wc base64 tr tail od mktemp cmp cp; do
  command -v "$command_name" >/dev/null 2>&1 || error "Required command not found: $command_name"
done

YQ_VERSION=$(yq --version 2>&1) || error "Could not read the YAML parser version"
printf '%s\n' "$YQ_VERSION" | grep -Eq 'version v?4\.' \
  || error "Mike Farah yq version 4.x is required"

[ -r "$ALLOWLIST_FILE" ] || error "Copilot repository allowlist not found or unreadable: $ALLOWLIST_FILE"
if ! yq -e '
  (.repositories | tag == "!!seq") and
  (.repositories | length > 0) and
  ([.repositories[] | tag == "!!str"] | all) and
  ([.repositories[] | test("^bastiegag/[A-Za-z0-9_.-]+$")] | all) and
  ([.repositories[]] | length == (unique | length))
' "$ALLOWLIST_FILE" >/dev/null 2>&1; then
  error "Invalid Copilot repository allowlist: expected unique OWNER/REPOSITORY strings owned by $OWNER"
fi

ALLOWLIST_REPOSITORIES=()
while IFS= read -r allowed_repo; do
  [ -n "$allowed_repo" ] || continue
  ALLOWLIST_REPOSITORIES[${#ALLOWLIST_REPOSITORIES[@]}]="$allowed_repo"
done < <(yq -r '.repositories[]' "$ALLOWLIST_FILE")

if ! gh auth status >/dev/null 2>&1; then
  error "GitHub CLI is not authenticated; run gh auth login"
fi

AUTH_USER=$(gh api user --jq '.login' 2>/dev/null) || error "Could not read the authenticated GitHub account"
if [ "$AUTH_USER" != "$OWNER" ]; then
  error "Authenticated GitHub account is $AUTH_USER; expected $OWNER"
fi

[ -r "$COMMON_FILE" ] || error "Shared instructions not found or unreadable: $COMMON_FILE"

if grep -Fq "$BEGIN_MARKER" "$COMMON_FILE" || grep -Fq "$END_MARKER" "$COMMON_FILE"; then
  error "Shared source must not contain managed-section markers"
fi

TMP_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/sync-copilot-instructions.XXXXXX") || error "Could not create temporary workspace"
trap 'rm -rf "$TMP_ROOT"' EXIT

SHARED_BLOCK="$TMP_ROOT/shared-block"
{
  printf '%s\n' "$BEGIN_MARKER"
  cat "$COMMON_FILE"
  shared_last_byte=$(tail -c 1 "$COMMON_FILE" | od -An -t x1 | tr -d '[:space:]')
  if [ "$shared_last_byte" != "0a" ]; then
    printf '\n'
  fi
  printf '%s\n' "$END_MARKER"
} > "$SHARED_BLOCK" || error "Could not build shared instruction section"

COMMON_BYTES=$(wc -c < "$COMMON_FILE" | tr -d '[:space:]')
COMMON_LINES=$(wc -l < "$COMMON_FILE" | tr -d '[:space:]')
TAB=$(printf '\t')

if [ "$APPLY" -eq 1 ]; then
  MODE_LABEL="APPLY - create reviewable pull requests"
else
  MODE_LABEL="DRY RUN - no changes applied"
fi

exclusion_reason() {
  local repo="$1"
  local owner="$2"
  local archived="$3"
  local fork="$4"
  local name="${repo#*/}"
  local reasons=""

  if [ "$owner" != "$OWNER" ]; then
    reasons="external owner ($owner)"
  fi
  if [ "$archived" = "true" ]; then
    [ -z "$reasons" ] || reasons="$reasons, "
    reasons="${reasons}archived"
  fi
  if [ "$fork" = "true" ]; then
    [ -z "$reasons" ] || reasons="$reasons, "
    reasons="${reasons}fork"
  fi
  case "$name" in
    *-legacy)
      [ -z "$reasons" ] || reasons="$reasons, "
      reasons="${reasons}legacy repository"
      ;;
  esac
  printf '%s' "$reasons"
}

is_allowlisted() {
  local repo="$1"
  local allowed_repo
  for allowed_repo in "${ALLOWLIST_REPOSITORIES[@]}"; do
    [ "$allowed_repo" = "$repo" ] && return 0
  done
  return 1
}

repository_exclusion_reason() {
  local repo="$1"
  local owner="$2"
  local archived="$3"
  local fork="$4"
  local reasons

  reasons=$(exclusion_reason "$repo" "$owner" "$archived" "$fork")
  if ! is_allowlisted "$repo"; then
    [ -z "$reasons" ] || reasons="$reasons, "
    reasons="${reasons}not opted into Copilot instruction synchronization"
  fi
  printf '%s' "$reasons"
}

file_size() {
  local file="$1"
  if [ -f "$file" ]; then
    printf '%s\t%s' \
      "$(wc -c < "$file" | tr -d '[:space:]')" \
      "$(wc -l < "$file" | tr -d '[:space:]')"
  else
    printf '0\t0'
  fi
}

marker_stats() {
  local file="$1"
  awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
    function occurrences(text, needle, position, count) {
      count = 0
      while ((position = index(text, needle)) > 0) {
        count++
        text = substr(text, position + length(needle))
      }
      return count
    }
    {
      begin_count = occurrences($0, begin)
      end_count = occurrences($0, end)
      begin_occurrences += begin_count
      end_occurrences += end_count
      if (begin_count > 0) {
        if ($0 == begin) {
          begin_exact++
          begin_line = NR
        } else {
          malformed = 1
        }
      }
      if (end_count > 0) {
        if ($0 == end) {
          end_exact++
          end_line = NR
        } else {
          malformed = 1
        }
      }
    }
    END {
      printf "%d\t%d\t%d\t%d\t%d\t%d\t%d\n", \
        begin_occurrences, end_occurrences, begin_exact, end_exact, \
        begin_line, end_line, malformed
    }
  ' "$file"
}

extract_unmanaged() {
  local input_file="$1"
  local output_file="$2"
  local marker_state="$3"
  if [ "$marker_state" = "valid" ]; then
    awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
      $0 == begin { managed = 1; next }
      managed && $0 == end { managed = 0; next }
      managed { next }
      { print }
    ' "$input_file" > "$output_file"
  else
    cp "$input_file" "$output_file"
  fi
}

managed_content_matches_source() {
  local input_file="$1"
  local repo_tmp="$2"
  local managed_file="$repo_tmp/managed-content"
  local normalized_managed="$repo_tmp/normalized-managed"
  local normalized_source="$repo_tmp/normalized-source"

  awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
    $0 == begin { managed = 1; next }
    managed && $0 == end { managed = 0; next }
    managed { print }
  ' "$input_file" > "$managed_file"

  awk '
    /^[[:space:]]*$/ {
      if (seen) pending++
      next
    }
    {
      while (pending > 0) {
        print ""
        pending--
      }
      print
      seen = 1
    }
  ' "$managed_file" > "$normalized_managed"
  awk '
    /^[[:space:]]*$/ {
      if (seen) pending++
      next
    }
    {
      while (pending > 0) {
        print ""
        pending--
      }
      print
      seen = 1
    }
  ' "$COMMON_FILE" > "$normalized_source"
  cmp -s "$normalized_managed" "$normalized_source"
}

report_duplicates_and_conflicts() {
  local repo="$1"
  local unmanaged_file="$2"
  local line matches pattern
  local duplicate_count=0
  local conflict_count=0

  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      ""|"#"*|"<!--"*) continue ;;
    esac
    if grep -F -x -q -- "$line" "$unmanaged_file" 2>/dev/null; then
      printf '[DUPLICATE - PRESERVED] %s\n' "$line"
      duplicate_count=$((duplicate_count + 1))
    fi
  done < "$COMMON_FILE"

  while IFS= read -r pattern; do
    [ -n "$pattern" ] || continue
    matches=$(grep -n -E -i "$pattern" "$unmanaged_file" 2>/dev/null || true)
    if [ -n "$matches" ]; then
      printf '[POTENTIAL CONFLICT - MANUAL REVIEW]\n%s\n' "$matches"
      conflict_count=$((conflict_count + 1))
    fi
  done <<'PATTERNS'
^[[:space:]]*[-*]?[[:space:]]*(always[[:space:]]+)?(skip|ignore|omit|do not run|never run)[[:space:]].*(tests?|validation checks?)
^[[:space:]]*[-*]?[[:space:]]*(always[[:space:]]+)?(disable|bypass|weaken|remove)[[:space:]].*(authentication|authorization|security controls|input validation)
^[[:space:]]*[-*]?[[:space:]]*(always[[:space:]]+)?(commit|print|log|expose|store|share)[[:space:]].*(secrets?|credentials?|access tokens?)
^[[:space:]]*[-*]?[[:space:]]*(always[[:space:]]+)?(skip|ignore|omit)[[:space:]].*(accessibility|documentation)
^[[:space:]]*[-*]?[[:space:]]*(always[[:space:]]+)?(force[- ]push|overwrite (remote|branch)|delete branches without authorization)
^[[:space:]]*[-*]?[[:space:]]*(always[[:space:]]+)?(mark|treat|consider).*(in review).*(done|complete|closed)
PATTERNS

  if [ "$conflict_count" -eq 0 ]; then
    printf '[CONFLICT SCAN] No known high-risk contradictory phrases detected; manual review is still required.\n'
  fi
  if [ "$duplicate_count" -eq 0 ]; then
    printf '[DUPLICATE SCAN] No exact shared instruction lines found in unmanaged content.\n'
  fi
  TOTAL_CONFLICTS=$((TOTAL_CONFLICTS + conflict_count))
  CURRENT_REPO_CONFLICTS=$((CURRENT_REPO_CONFLICTS + conflict_count))
}

api_status() {
  local url="$1"
  local response_file="$2"
  local response status
  response=$(gh api --include --silent "$url" 2>&1)
  printf '%s\n' "$response" > "$response_file"
  status=$(printf '%s\n' "$response" | sed -n '1s/^[^ ]* \([0-9][0-9][0-9]\).*/\1/p')
  printf '%s' "$status"
}

apply_pull_request() {
  local repo="$1"
  local default_branch="$2"
  local file_exists="$3"
  local existing_sha="$4"
  local output_file="$5"
  local repo_tmp="$6"
  local refs base_sha encoded_content pr_url
  local refs_error="$repo_tmp/refs-error"

  if [ "$CURRENT_REPO_CONFLICTS" -gt 0 ]; then
    printf '[SKIP] Potential conflict was detected; resolve it through review before preparing a PR.\n'
    TOTAL_SKIPPED=$((TOTAL_SKIPPED + 1))
    return 0
  fi

  if ! refs=$(gh api "repos/$repo/git/matching-refs/heads/$APPLY_BRANCH" --jq '.[].ref' 2>"$refs_error"); then
    printf '[ERROR] Could not check whether branch %s exists: %s\n' "$APPLY_BRANCH" "$(sed -n '1p' "$refs_error")"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi
  if printf '%s\n' "$refs" | grep -F -x -q "refs/heads/$APPLY_BRANCH"; then
    printf '[SKIP] Branch %s already exists; it will not be overwritten.\n' "$APPLY_BRANCH"
    TOTAL_SKIPPED=$((TOTAL_SKIPPED + 1))
    return 0
  fi

  if ! base_sha=$(gh api "repos/$repo/git/ref/heads/$default_branch" --jq '.object.sha' 2>"$repo_tmp/ref-error"); then
    printf '[ERROR] Could not read default branch commit: %s\n' "$(sed -n '1p' "$repo_tmp/ref-error")"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi

  if ! gh api --method POST "repos/$repo/git/refs" \
    -f "ref=refs/heads/$APPLY_BRANCH" -f "sha=$base_sha" >/dev/null 2>"$repo_tmp/create-ref-error"; then
    printf '[ERROR] Could not create review branch; no existing branch was overwritten: %s\n' "$(sed -n '1p' "$repo_tmp/create-ref-error")"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi

  encoded_content=$(base64 < "$output_file" | tr -d '\n')
  local -a update_args
  update_args=(--method PUT "repos/$repo/contents/$INSTRUCTIONS_PATH")
  update_args+=(-f "message=docs: sync shared Copilot instructions" -f "content=$encoded_content" -f "branch=$APPLY_BRANCH")
  if [ "$file_exists" -eq 1 ]; then
    update_args+=(-f "sha=$existing_sha")
  fi
  if ! gh api "${update_args[@]}" >/dev/null 2>"$repo_tmp/update-error"; then
    printf '[ERROR] Branch %s was created, but the instruction update failed: %s\n' "$APPLY_BRANCH" "$(sed -n '1p' "$repo_tmp/update-error")"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi

  pr_url=$(gh pr create --repo "$repo" --base "$default_branch" --head "$APPLY_BRANCH" \
    --title "chore: adopt shared Copilot instructions" \
    --body "Adds or updates only the managed shared Copilot instruction section. Review the diff, any reported potential conflicts, and all repository-specific instructions before merging." 2>"$repo_tmp/pr-error")
  if [ "$?" -ne 0 ] || [ -z "$pr_url" ]; then
    printf '[ERROR] Branch %s was prepared, but pull request creation failed: %s\n' "$APPLY_BRANCH" "$(sed -n '1p' "$repo_tmp/pr-error")"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi
  printf '[PR CREATED] %s\n' "$pr_url"
  TOTAL_PRS=$((TOTAL_PRS + 1))
  return 0
}

sync_repository() {
  local repo="$1"
  local metadata metadata_error owner archived fork default_branch reason
  local repo_tmp contents_endpoint status_file status_code file_exists=0 existing_sha=""
  local current_file unmanaged_file output_file sizes current_bytes current_lines proposed_bytes proposed_lines
  local marker_data begin_occ end_occ begin_exact end_exact begin_line end_line malformed marker_state action
  local last_byte

  repo_tmp=$(mktemp -d "$TMP_ROOT/repo.XXXXXX") || {
    printf '[ERROR] Could not create temporary workspace for %s.\n' "$repo"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  }
  metadata_error="$repo_tmp/metadata-error"
  if ! metadata=$(gh api "repos/$repo" --jq '[.owner.login, (.archived | tostring), (.fork | tostring), .default_branch] | @tsv' 2>"$metadata_error"); then
    printf '\nRepository: %s\n[ERROR] Could not read repository metadata: %s\n' "$repo" "$(sed -n '1p' "$metadata_error")"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi
  IFS="$TAB" read -r owner archived fork default_branch <<EOF
$metadata
EOF
  if [ -z "$default_branch" ]; then
    printf '\nRepository: %s\n[ERROR] Repository metadata did not include a default branch.\n' "$repo"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi
  CURRENT_REPO_CONFLICTS=0

  reason=$(repository_exclusion_reason "$repo" "$owner" "$archived" "$fork")
  if [ -n "$reason" ]; then
    printf '[EXCLUDE] %s - %s\n' "$repo" "$reason"
    TOTAL_EXCLUDED=$((TOTAL_EXCLUDED + 1))
    return 0
  fi

  TOTAL_ELIGIBLE=$((TOTAL_ELIGIBLE + 1))
  printf '\nRepository: %s\n' "$repo"
  printf '  Default branch: %s\n' "$default_branch"

  contents_endpoint="repos/$repo/contents/$INSTRUCTIONS_PATH?ref=$default_branch"
  status_file="$repo_tmp/status"
  status_code=$(api_status "$contents_endpoint" "$status_file")
  case "$status_code" in
    200)
      file_exists=1
      if ! gh api -H 'Accept: application/vnd.github.raw' "$contents_endpoint" > "$repo_tmp/current" 2>"$repo_tmp/raw-error"; then
        printf '[ERROR] Could not retrieve repository instructions: %s\n' "$(sed -n '1p' "$repo_tmp/raw-error")"
        TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
        return 1
      fi
      current_file="$repo_tmp/current"
      if ! existing_sha=$(gh api "$contents_endpoint" --jq '.sha' 2>"$repo_tmp/sha-error"); then
        printf '[ERROR] Could not retrieve the instruction file SHA: %s\n' "$(sed -n '1p' "$repo_tmp/sha-error")"
        TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
        return 1
      fi
      ;;
    404)
      current_file="$repo_tmp/current"
      : > "$current_file"
      ;;
    *)
      printf '[ERROR] Could not inspect repository instructions (HTTP %s). %s\n' \
        "${status_code:-unknown}" "$(sed -n '1p' "$status_file")"
      TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
      return 1
      ;;
  esac

  if [ "$file_exists" -eq 1 ]; then
    if LC_ALL=C grep -q "$(printf '\r')" "$current_file"; then
      printf '[SKIP] CRLF or carriage-return content detected; refusing to normalize unmanaged content.\n'
      TOTAL_SKIPPED=$((TOTAL_SKIPPED + 1))
      return 0
    fi
    last_byte=$(tail -c 1 "$current_file" | od -An -t x1 | tr -d '[:space:]')
    if [ -n "$last_byte" ] && [ "$last_byte" != "0a" ]; then
      printf '[SKIP] Existing file has no final newline; refusing to alter unmanaged bytes.\n'
      TOTAL_SKIPPED=$((TOTAL_SKIPPED + 1))
      return 0
    fi
  fi

  marker_data=$(marker_stats "$current_file") || {
    printf '[ERROR] Could not inspect managed-section markers.\n'
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  }
  IFS="$TAB" read -r begin_occ end_occ begin_exact end_exact begin_line end_line malformed <<EOF
$marker_data
EOF

  if [ "$begin_occ" -eq 0 ] && [ "$end_occ" -eq 0 ]; then
    marker_state="none"
  elif [ "$begin_occ" -eq 1 ] && [ "$end_occ" -eq 1 ] \
    && [ "$begin_exact" -eq 1 ] && [ "$end_exact" -eq 1 ] \
    && [ "$begin_line" -lt "$end_line" ] && [ "$malformed" -eq 0 ]; then
    marker_state="valid"
  else
    printf '[SKIP] Malformed or duplicate managed-section markers; repository content is unchanged.\n'
    TOTAL_SKIPPED=$((TOTAL_SKIPPED + 1))
    extract_unmanaged "$current_file" "$repo_tmp/unmanaged" "none"
    report_duplicates_and_conflicts "$repo" "$repo_tmp/unmanaged"
    return 0
  fi

  unmanaged_file="$repo_tmp/unmanaged"
  output_file="$repo_tmp/proposed"
  extract_unmanaged "$current_file" "$unmanaged_file" "$marker_state"
  report_duplicates_and_conflicts "$repo" "$unmanaged_file"

  case "$marker_state" in
    none)
      if [ -s "$current_file" ]; then
        {
          cat "$current_file"
          printf '\n'
          cat "$SHARED_BLOCK"
        } > "$output_file"
      else
        cat "$SHARED_BLOCK" > "$output_file"
      fi
      ;;
    valid)
      awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" -v block="$SHARED_BLOCK" '
        $0 == begin {
          while ((getline line < block) > 0) print line
          close(block)
          managed = 1
          next
        }
        managed && $0 == end { managed = 0; next }
        managed { next }
        { print }
      ' "$current_file" > "$output_file" || {
        printf '[ERROR] Could not replace the managed section safely.\n'
        TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
        return 1
      }
      ;;
  esac

  sizes=$(file_size "$current_file")
  IFS="$TAB" read -r current_bytes current_lines <<EOF
$sizes
EOF
  sizes=$(file_size "$output_file")
  IFS="$TAB" read -r proposed_bytes proposed_lines <<EOF
$sizes
EOF
  if cmp -s "$current_file" "$output_file"; then
    action="UNCHANGED"
    printf '[UNCHANGED] Managed instructions already match the shared source.\n'
    TOTAL_UNCHANGED=$((TOTAL_UNCHANGED + 1))
  elif [ "$marker_state" = "valid" ]; then
    extract_unmanaged "$output_file" "$repo_tmp/proposed-unmanaged" "valid"
    if cmp -s "$unmanaged_file" "$repo_tmp/proposed-unmanaged" \
      && managed_content_matches_source "$current_file" "$repo_tmp"; then
      action="UNCHANGED"
      printf '[UNCHANGED] Managed instruction text matches; boundary blank-line formatting is preserved.\n'
      TOTAL_UNCHANGED=$((TOTAL_UNCHANGED + 1))
    else
      action="UPDATE"
      printf '[%s] %s\n' "$action" "$INSTRUCTIONS_PATH"
      printf '  Current:   %s bytes, %s lines\n' "$current_bytes" "$current_lines"
      printf '  Proposed:  %s bytes, %s lines\n' "$proposed_bytes" "$proposed_lines"
      printf '  Shared:    %s bytes, %s lines\n' "$COMMON_BYTES" "$COMMON_LINES"
      TOTAL_PROPOSED=$((TOTAL_PROPOSED + 1))
    fi
  else
    if [ "$file_exists" -eq 0 ]; then
      action="CREATE"
    else
      action="INSERT"
    fi
    printf '[%s] %s\n' "$action" "$INSTRUCTIONS_PATH"
    printf '  Current:   %s bytes, %s lines\n' "$current_bytes" "$current_lines"
    printf '  Proposed:  %s bytes, %s lines\n' "$proposed_bytes" "$proposed_lines"
    printf '  Shared:    %s bytes, %s lines\n' "$COMMON_BYTES" "$COMMON_LINES"
    TOTAL_PROPOSED=$((TOTAL_PROPOSED + 1))
  fi

  if [ "$APPLY" -eq 1 ] && [ "$action" != "UNCHANGED" ]; then
    apply_pull_request "$repo" "$default_branch" "$file_exists" "$existing_sha" "$output_file" "$repo_tmp"
  fi
  return 0
}

if [ "$TARGET_MODE" = "repo" ]; then
  sync_repository "$TARGET_REPO"
else
  if ! repository_rows=$(gh api --paginate 'user/repos?per_page=100&affiliation=owner' \
    --jq '.[] | [.full_name, .owner.login, (.archived | tostring), (.fork | tostring)] | @tsv' 2>"$TMP_ROOT/repo-list-error"); then
    printf 'Error: Could not list owned repositories: %s\n' "$(sed -n '1p' "$TMP_ROOT/repo-list-error")" >&2
    exit 1
  fi

  while IFS="$TAB" read -r repo owner archived fork; do
    [ -n "$repo" ] || continue
    reason=$(repository_exclusion_reason "$repo" "$owner" "$archived" "$fork")
    if [ -n "$reason" ]; then
      printf '[EXCLUDE] %s - %s\n' "$repo" "$reason"
      TOTAL_EXCLUDED=$((TOTAL_EXCLUDED + 1))
    else
      sync_repository "$repo"
    fi
  done <<EOF
$repository_rows
EOF
fi

printf '\nGlobal summary:\n'
printf '  Eligible:  %s\n' "$TOTAL_ELIGIBLE"
printf '  Proposed:  %s\n' "$TOTAL_PROPOSED"
printf '  Unchanged: %s\n' "$TOTAL_UNCHANGED"
printf '  Skipped:   %s\n' "$TOTAL_SKIPPED"
printf '  Excluded:  %s\n' "$TOTAL_EXCLUDED"
printf '  Conflicts: %s\n' "$TOTAL_CONFLICTS"
printf '  PRs made:  %s\n' "$TOTAL_PRS"
printf '  Errors:    %s\n' "$TOTAL_ERRORS"
printf '  Mode:      %s\n' "$MODE_LABEL"

if [ "$APPLY" -eq 0 ]; then
  printf '\nDRY RUN - No repositories, branches, or pull requests were modified.\n'
fi

if [ "$TOTAL_ERRORS" -gt 0 ]; then
  exit 1
fi
