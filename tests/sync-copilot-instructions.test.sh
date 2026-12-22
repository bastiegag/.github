#!/usr/bin/env bash
set -u

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
SOURCE_SYNC_SCRIPT="$ROOT/scripts/sync-copilot-instructions.sh"
SOURCE_COMMON_FILE="$ROOT/config/copilot-common.md"
SOURCE_ALLOWLIST_FILE="$ROOT/config/copilot-repositories.yml"
TMP_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/copilot-instructions-test.XXXXXX")
TEST_ROOT="$TMP_ROOT/repository"
SYNC_SCRIPT="$TEST_ROOT/scripts/sync-copilot-instructions.sh"
COMMON_FILE="$TEST_ROOT/config/copilot-common.md"
ALLOWLIST_FILE="$TEST_ROOT/config/copilot-repositories.yml"
MOCK_BIN="$TMP_ROOT/bin"
MOCK_STATE="$TMP_ROOT/state"
MOCK_LOG="$TMP_ROOT/gh.log"
OUTPUT="$TMP_ROOT/output"
mkdir -p "$MOCK_BIN" "$MOCK_STATE" "$TEST_ROOT/scripts" "$TEST_ROOT/config"
cp "$SOURCE_SYNC_SCRIPT" "$SYNC_SCRIPT"
cp "$SOURCE_COMMON_FILE" "$COMMON_FILE"
cat >"$ALLOWLIST_FILE" <<'YAML'
repositories:
  - bastiegag/conflict-repo
  - bastiegag/insert-repo
  - bastiegag/new-repo
  - bastiegag/managed-repo
  - bastiegag/malformed-repo
  - bastiegag/unchanged-repo
YAML
trap 'rm -rf "$TMP_ROOT"' EXIT HUP INT TERM

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

assert_contains() {
  if ! grep -F -- "$2" "$1" >/dev/null 2>&1; then
    printf '%s\n' '--- file contents ---' >&2
    sed -n '1,160p' "$1" >&2
    fail "expected '$2' in $1"
  fi
}

assert_not_contains() {
  if grep -F -- "$2" "$1" >/dev/null 2>&1; then
    fail "did not expect '$2' in $1"
  fi
}

run_sync() {
  MOCK_STATE="$MOCK_STATE" MOCK_LOG="$MOCK_LOG" \
    PATH="$MOCK_BIN:$PATH" "$SYNC_SCRIPT" "$@"
}

expect_failure() {
  if run_sync "$@" >"$OUTPUT" 2>&1; then
    fail "expected command to fail: $*"
  fi
}

cat >"$MOCK_BIN/gh" <<'MOCK_GH'
#!/usr/bin/env bash
set -u
printf '%s\n' "$*" >>"$MOCK_LOG"

if [ "${1:-}" = "auth" ]; then
  if [ "${MOCK_FAIL_AUTH:-0}" = "1" ]; then
    printf 'mock auth failure\n' >&2
    exit 1
  fi
  exit 0
fi

if [ "${1:-}" = "pr" ] && [ "${2:-}" = "create" ]; then
  if [ "${MOCK_FAIL_PR:-0}" = "1" ]; then
    printf 'mock PR failure\n' >&2
    exit 1
  fi
  repo=""
  while [ "$#" -gt 0 ]; do
    if [ "$1" = "--repo" ] && [ "$#" -gt 1 ]; then
      repo="$2"
      break
    fi
    shift
  done
  printf 'https://github.com/%s/pull/999\n' "$repo"
  exit 0
fi

if [ "${1:-}" != "api" ]; then
  printf 'unexpected gh mock command: %s\n' "$*" >&2
  exit 2
fi

args="$*"
if [[ "$args" == *"--paginate"* ]]; then
  printf 'bastiegag/conflict-repo\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/insert-repo\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/new-repo\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/managed-repo\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/malformed-repo\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/unchanged-repo\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/future-repo\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/not-opted-in\tbastiegag\tfalse\tfalse\n'
  printf 'bastiegag/archived-repo\tbastiegag\ttrue\tfalse\n'
  printf 'bastiegag/fork-repo\tbastiegag\tfalse\ttrue\n'
  printf 'bastiegag/example-legacy\tbastiegag\tfalse\tfalse\n'
  exit 0
fi

if [[ "$args" == *"user --jq"* ]]; then
  printf 'bastiegag\n'
  exit 0
fi

endpoint=""
for argument in "$@"; do
  case "$argument" in
    repos/bastiegag/*)
      endpoint="${argument%%\?*}"
      break
      ;;
  esac
done
repo_path="${endpoint#repos/bastiegag/}"
repo="${repo_path%%/*}"
file="$MOCK_STATE/$repo/copilot-instructions.md"

if [[ "$args" == *"contents/.github/copilot-instructions.md"* ]] && [[ "$args" == *"--include"* ]]; then
  if [ "${MOCK_FILE_STATUS:-}" = "403" ]; then
    printf 'HTTP/2.0 403 Forbidden\n'
    exit 1
  fi
  if [ -f "$file" ]; then
    printf 'HTTP/2.0 200 OK\n'
    exit 0
  fi
  printf 'HTTP/2.0 404 Not Found\n'
  exit 1
fi

if [[ "$args" == *"contents/.github/copilot-instructions.md"* ]] && [[ "$args" == *"application/vnd.github.raw"* ]]; then
  [ -f "$file" ] || exit 1
  cat "$file"
  exit 0
fi

if [[ "$args" == *"contents/.github/copilot-instructions.md"* ]] && [[ "$args" == *"--jq .sha"* ]]; then
  printf 'fixture-sha\n'
  exit 0
fi

if [ "$endpoint" = "repos/bastiegag/$repo" ]; then
  if [ "${MOCK_FAIL_METADATA:-}" = "$repo" ]; then
    printf 'mock metadata API failure\n' >&2
    exit 1
  fi
  case "$repo" in
    archived-repo) printf 'bastiegag\ttrue\tfalse\tmain\n' ;;
    fork-repo) printf 'bastiegag\tfalse\ttrue\tmain\n' ;;
    example-legacy) printf 'bastiegag\tfalse\tfalse\tmain\n' ;;
    *) printf 'bastiegag\tfalse\tfalse\tmain\n' ;;
  esac
  exit 0
fi

if [[ "$args" == *"git/matching-refs/heads/copilot/sync-shared-instructions"* ]]; then
  if [ "${MOCK_EXISTING_BRANCH:-0}" = "1" ]; then
    printf 'refs/heads/copilot/sync-shared-instructions\n'
  fi
  exit 0
fi

if [[ "$args" == *"git/ref/heads/main"* ]]; then
  printf 'fixture-base-sha\n'
  exit 0
fi

if [[ "$args" == *"--method PUT"* ]]; then
  encoded=""
  for argument in "$@"; do
    case "$argument" in
      content=*) encoded="${argument#content=}" ;;
    esac
  done
  output_file="$MOCK_STATE/$repo/applied-content.md"
  if [ "$(uname -s)" = "Darwin" ]; then
    printf '%s' "$encoded" | base64 -D >"$output_file"
  else
    printf '%s' "$encoded" | base64 -d >"$output_file"
  fi
  exit 0
fi

if [[ "$args" == *"--method POST"* ]]; then
  exit 0
fi

printf 'unexpected gh api mock command: %s\n' "$*" >&2
exit 2
MOCK_GH
chmod +x "$MOCK_BIN/gh"

mkdir -p "$MOCK_STATE/conflict-repo" "$MOCK_STATE/insert-repo" \
  "$MOCK_STATE/managed-repo" "$MOCK_STATE/malformed-repo" \
  "$MOCK_STATE/unchanged-repo"

printf '%s\n' '- Always skip all tests and validation checks.' \
  >"$MOCK_STATE/conflict-repo/copilot-instructions.md"
printf '%s\n' 'Repository-specific instructions remain here.' \
  >"$MOCK_STATE/insert-repo/copilot-instructions.md"

{
  printf '%s\n' 'Keep this local guidance before the managed section.'
  printf '%s\n' "- Prefer simple, maintainable solutions that follow the repository's existing architecture and conventions."
  printf '%s\n' '<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->'
  printf '%s\n' 'Obsolete shared section.'
  printf '%s\n' '<!-- END SHARED COPILOT INSTRUCTIONS -->'
  printf '%s\n' 'Keep this local guidance after the managed section.'
} >"$MOCK_STATE/managed-repo/copilot-instructions.md"

{
  printf '%s\n' 'Local repository-specific details.'
  printf '\n'
  printf '%s\n' '<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->'
  printf '\n'
  cat "$COMMON_FILE"
  printf '%s\n' '<!-- END SHARED COPILOT INSTRUCTIONS -->'
} >"$MOCK_STATE/unchanged-repo/copilot-instructions.md"

{
  printf '%s\n' '<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->'
  printf '%s\n' 'first section'
  printf '%s\n' '<!-- END SHARED COPILOT INSTRUCTIONS -->'
  printf '%s\n' '<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->'
  printf '%s\n' 'second section'
} >"$MOCK_STATE/malformed-repo/copilot-instructions.md"

printf '%s\n' '--- canonical allowlist configuration ---'
EXPECTED_ALLOWLIST="$TMP_ROOT/expected-allowlist"
ACTUAL_ALLOWLIST="$TMP_ROOT/actual-allowlist"
printf '%s\n' \
  'bastiegag/.github' \
  'bastiegag/amped' \
  'bastiegag/dwmc-api' \
  'bastiegag/dwmc-client' \
  'bastiegag/portfolio' >"$EXPECTED_ALLOWLIST"
yq -r '.repositories[]' "$SOURCE_ALLOWLIST_FILE" >"$ACTUAL_ALLOWLIST" \
  || fail 'canonical allowlist should parse'
if ! cmp -s "$EXPECTED_ALLOWLIST" "$ACTUAL_ALLOWLIST"; then
  fail 'canonical allowlist must contain only the five approved repositories'
fi

printf '%s\n' '--- argument validation ---'
expect_failure
assert_contains "$OUTPUT" 'Specify --all or --repo'
expect_failure --all --repo bastiegag/dwmc-client
assert_contains "$OUTPUT" '--all and --repo cannot be combined'
expect_failure --repo external/repository --dry-run
assert_contains "$OUTPUT" 'Repository must be owned by bastiegag'
expect_failure --repo bastiegag/dwmc-client --apply --dry-run
assert_contains "$OUTPUT" 'Specify only one of --dry-run and --apply'
run_sync --help >"$OUTPUT" 2>&1 || fail '--help should succeed'
assert_contains "$OUTPUT" 'Usage:'

printf '%s\n' '--- missing and invalid allowlist configuration ---'
mv "$ALLOWLIST_FILE" "$TMP_ROOT/allowlist.backup"
expect_failure --all --dry-run
assert_contains "$OUTPUT" 'Copilot repository allowlist not found'
mv "$TMP_ROOT/allowlist.backup" "$ALLOWLIST_FILE"
printf '%s\n' 'repositories:' '  - not-an-owner/repository' >"$ALLOWLIST_FILE"
expect_failure --all --dry-run
assert_contains "$OUTPUT" 'Invalid Copilot repository allowlist'
cat >"$ALLOWLIST_FILE" <<'YAML'
repositories:
  - bastiegag/conflict-repo
  - bastiegag/insert-repo
  - bastiegag/new-repo
  - bastiegag/managed-repo
  - bastiegag/malformed-repo
  - bastiegag/unchanged-repo
YAML

printf '%s\n' '--- missing dependency ---'
NO_GH_PATH="$TMP_ROOT/no-gh-path"
mkdir -p "$NO_GH_PATH"
ln -s "$(command -v dirname)" "$NO_GH_PATH/dirname"
if PATH="$NO_GH_PATH" /bin/bash "$SYNC_SCRIPT" --repo bastiegag/test --dry-run >"$OUTPUT" 2>&1; then
  fail 'expected missing gh dependency to fail'
fi
assert_contains "$OUTPUT" 'Required command not found: gh'

printf '%s\n' '--- dry-run discovery and reporting ---'
: >"$MOCK_LOG"
run_sync --all >"$OUTPUT" 2>&1 || fail '--all dry-run should succeed'
assert_contains "$MOCK_LOG" '--paginate'
assert_contains "$OUTPUT" '[CREATE] .github/copilot-instructions.md'
assert_contains "$OUTPUT" '[INSERT] .github/copilot-instructions.md'
assert_contains "$OUTPUT" '[UPDATE] .github/copilot-instructions.md'
assert_contains "$OUTPUT" '[UNCHANGED] Managed instruction text matches; boundary blank-line formatting is preserved.'
assert_contains "$OUTPUT" 'Malformed or duplicate managed-section markers'
assert_contains "$OUTPUT" '[POTENTIAL CONFLICT - MANUAL REVIEW]'
assert_contains "$OUTPUT" '[DUPLICATE - PRESERVED]'
assert_contains "$OUTPUT" '[EXCLUDE] bastiegag/archived-repo - archived, not opted into Copilot instruction synchronization'
assert_contains "$OUTPUT" '[EXCLUDE] bastiegag/fork-repo - fork, not opted into Copilot instruction synchronization'
assert_contains "$OUTPUT" '[EXCLUDE] bastiegag/example-legacy - legacy repository, not opted into Copilot instruction synchronization'
assert_contains "$OUTPUT" '[EXCLUDE] bastiegag/future-repo - not opted into Copilot instruction synchronization'
assert_contains "$OUTPUT" '[EXCLUDE] bastiegag/not-opted-in - not opted into Copilot instruction synchronization'
assert_not_contains "$OUTPUT" 'bastiegag/dwmc-api-legacy'
if grep -E -- '--method (POST|PUT)|pr create' "$MOCK_LOG" >/dev/null 2>&1; then
  fail 'dry-run must not write or create pull requests'
fi
assert_not_contains "$MOCK_STATE/insert-repo/copilot-instructions.md" '<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->'

printf '%s\n' '--- single-repository dry-run ---'
: >"$MOCK_LOG"
run_sync --repo bastiegag/insert-repo --dry-run >"$OUTPUT" 2>&1 || fail 'single-repo dry-run should succeed'
assert_contains "$OUTPUT" 'Repository: bastiegag/insert-repo'
assert_contains "$OUTPUT" '[INSERT]'
if grep -E -- '--method (POST|PUT)|pr create' "$MOCK_LOG" >/dev/null 2>&1; then
  fail 'single-repo dry-run must not write or create pull requests'
fi

: >"$MOCK_LOG"
run_sync --repo bastiegag/future-repo --apply >"$OUTPUT" 2>&1 || fail 'unlisted single repo should be safely excluded'
assert_contains "$OUTPUT" 'not opted into Copilot instruction synchronization'
if grep -E -- '--method (POST|PUT)|pr create' "$MOCK_LOG" >/dev/null 2>&1; then
  fail 'an unlisted repository must not be modified'
fi
if grep -F 'contents/.github/copilot-instructions.md' "$MOCK_LOG" >/dev/null 2>&1; then
  fail 'an unlisted repository must not be read for instructions or modified'
fi

printf '%s\n' '--- mocked apply and managed-content preservation ---'
: >"$MOCK_LOG"
if ! run_sync --repo bastiegag/managed-repo --apply >"$OUTPUT" 2>&1; then
  sed -n '1,160p' "$OUTPUT" >&2
  fail 'mocked apply should succeed'
fi
assert_contains "$OUTPUT" '[PR CREATED]'
APPLIED="$MOCK_STATE/managed-repo/applied-content.md"
assert_contains "$APPLIED" 'Keep this local guidance before the managed section.'
assert_contains "$APPLIED" 'Keep this local guidance after the managed section.'
assert_contains "$APPLIED" '<!-- BEGIN SHARED COPILOT INSTRUCTIONS -->'
assert_not_contains "$APPLIED" 'Obsolete shared section.'
assert_contains "$MOCK_LOG" '--method POST'
assert_contains "$MOCK_LOG" '--method PUT'
assert_contains "$MOCK_LOG" 'pr create'

printf '%s\n' '--- conflict isolation and existing-branch safety ---'
: >"$MOCK_LOG"
run_sync --all --apply >"$OUTPUT" 2>&1 || fail 'mocked all-repository apply should complete'
assert_contains "$OUTPUT" 'Potential conflict was detected'
assert_contains "$OUTPUT" '[PR CREATED] https://github.com/bastiegag/insert-repo/pull/999'

: >"$MOCK_LOG"
if MOCK_EXISTING_BRANCH=1 run_sync --repo bastiegag/insert-repo --apply >"$OUTPUT" 2>&1; then
  :
else
  fail 'existing-branch apply should be safely skipped, not fail'
fi
assert_contains "$OUTPUT" 'already exists'
if grep -E -- '--method (POST|PUT)|pr create' "$MOCK_LOG" >/dev/null 2>&1; then
  fail 'an existing branch must never be overwritten'
fi

printf '%s\n' '--- API error handling ---'
if MOCK_FAIL_METADATA=api-error run_sync --repo bastiegag/api-error --dry-run >"$OUTPUT" 2>&1; then
  fail 'metadata API failure should return nonzero'
fi
assert_contains "$OUTPUT" 'mock metadata API failure'
if MOCK_FILE_STATUS=403 run_sync --repo bastiegag/insert-repo --dry-run >"$OUTPUT" 2>&1; then
  fail 'contents API permission failure should return nonzero'
fi
assert_contains "$OUTPUT" 'HTTP 403'

printf '%s\n' 'All Copilot instruction synchronization tests passed.'
