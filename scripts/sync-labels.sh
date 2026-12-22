#!/usr/bin/env bash

set -u

OWNER="bastiegag"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/../config/labels.yml"
APPLY=0
TARGET_MODE=""
TARGET_REPO=""
TOTAL_CREATED=0
TOTAL_UPDATED=0
TOTAL_UNCHANGED=0
TOTAL_PRESERVED=0
TOTAL_FAILURES=0
TOTAL_EXCLUDED=0
REPOSITORIES=()

usage() {
  cat <<'USAGE'
Usage:
  sync-labels.sh --all [--dry-run | --apply]
  sync-labels.sh --repo OWNER/REPOSITORY [--dry-run | --apply]
  sync-labels.sh --help

Preview is the default. GitHub is modified only when --apply is explicit.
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

if ! command -v gh >/dev/null 2>&1; then
  error "GitHub CLI (gh) is required"
fi
if ! gh auth status >/dev/null 2>&1; then
  error "GitHub CLI is not authenticated; run gh auth login"
fi
if ! command -v yq >/dev/null 2>&1; then
  error "Mike Farah yq version 4.x is required"
fi
if ! yq --version 2>&1 | grep -Eq 'version v?4\.'; then
  error "Unsupported YAML parser; install Mike Farah yq version 4.x"
fi
if [ ! -f "$CONFIG_FILE" ]; then
  error "Configuration file not found: $CONFIG_FILE"
fi

if ! yq -e '
  (.labels | tag == "!!seq") and
  (.labels | length > 0) and
  ([.labels[] | (.name | tag == "!!str")] | all) and
  ([.labels[] | (.color | tag == "!!str")] | all) and
  ([.labels[] | (.description | tag == "!!str")] | all) and
  ([.labels[] | (.name | test("^[^\\t\\r\\n]{1,50}$"))] | all) and
  ([.labels[] | (.color | test("^[0-9A-Fa-f]{6}$"))] | all) and
  ([.labels[] | (.description | test("^[^\\t\\r\\n]+$"))] | all) and
  ([.labels[] | (.name | test("[^[:space:]]"))] | all) and
  ([.labels[] | (.description | test("[^[:space:]]"))] | all) and
  ([.labels[] | ((.description | length) <= 100)] | all) and
  ([.labels[].name] | length == (unique | length))
' "$CONFIG_FILE" >/dev/null 2>&1; then
  error "Invalid label configuration: check label names, six-digit colors, descriptions, and duplicate names"
fi

CONFIG_NAMES=()
CONFIG_COLORS=()
CONFIG_DESCRIPTIONS=()
while IFS="$(printf '\t')" read -r label_name label_color label_description; do
  [ -n "$label_name" ] || continue
  CONFIG_NAMES[${#CONFIG_NAMES[@]}]="$label_name"
  CONFIG_COLORS[${#CONFIG_COLORS[@]}]="$label_color"
  CONFIG_DESCRIPTIONS[${#CONFIG_DESCRIPTIONS[@]}]="$label_description"
done < <(yq -r '.labels[] | [.name, .color, .description] | @tsv' "$CONFIG_FILE")

if [ "$APPLY" -eq 1 ]; then
  MODE_LABEL="APPLY"
else
  MODE_LABEL="DRY RUN"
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

sync_repository() {
  local repo="$1"
  local metadata_json owner archived fork reason
  local labels_json label_name label_color label_description
  local index existing_index current_color current_description
  local created=0 updated=0 unchanged=0 preserved=0 failures=0
  local i j
  local -a existing_names=()
  local -a existing_colors=()
  local -a existing_descriptions=()

  if ! metadata_json=$(gh api "repos/$repo" 2>/dev/null); then
    printf '\nRepository: %s\n[ERROR] Could not read repository metadata; check that it exists and that your account can access it.\n' "$repo"
    TOTAL_FAILURES=$((TOTAL_FAILURES + 1))
    return 1
  fi
  owner=$(printf '%s' "$metadata_json" | yq -p=json -r '.owner.login' 2>/dev/null) || owner=""
  archived=$(printf '%s' "$metadata_json" | yq -p=json -r '.archived' 2>/dev/null) || archived=""
  fork=$(printf '%s' "$metadata_json" | yq -p=json -r '.fork' 2>/dev/null) || fork=""

  reason=$(exclusion_reason "$repo" "$owner" "$archived" "$fork")
  if [ -n "$reason" ]; then
    printf '[EXCLUDE] %s — %s\n' "$repo" "$reason"
    TOTAL_EXCLUDED=$((TOTAL_EXCLUDED + 1))
    return 0
  fi

  printf '\nRepository: %s\n' "$repo"
  if ! labels_json=$(gh label list --repo "$repo" --limit 1000 --json name,color,description 2>/dev/null); then
    printf '[ERROR] Could not list labels; check repository access and permissions.\n'
    TOTAL_FAILURES=$((TOTAL_FAILURES + 1))
    return 1
  fi

  while IFS="$(printf '\t')" read -r label_name label_color label_description; do
    [ -n "$label_name" ] || continue
    existing_names[${#existing_names[@]}]="$label_name"
    existing_colors[${#existing_colors[@]}]="$label_color"
    existing_descriptions[${#existing_descriptions[@]}]="$label_description"
  done < <(printf '%s' "$labels_json" | yq -p=json -r '.[] | [.name, (.color // ""), (.description // "")] | @tsv')

  for index in "${!CONFIG_NAMES[@]}"; do
    label_name="${CONFIG_NAMES[$index]}"
    label_color="${CONFIG_COLORS[$index]}"
    label_description="${CONFIG_DESCRIPTIONS[$index]}"
    existing_index=-1
    for i in "${!existing_names[@]}"; do
      if [ "${existing_names[$i]}" = "$label_name" ]; then
        existing_index="$i"
        break
      fi
    done

    if [ "$existing_index" -lt 0 ]; then
      printf '[CREATE] %s\n' "$label_name"
      if [ "$APPLY" -eq 1 ]; then
        if gh label create "$label_name" --repo "$repo" --color "$label_color" --description "$label_description" >/dev/null 2>&1; then
          created=$((created + 1))
        else
          printf '[ERROR] Failed to create %s; check repository write permissions.\n' "$label_name"
          failures=$((failures + 1))
        fi
      else
        created=$((created + 1))
      fi
      continue
    fi

    current_color=$(printf '%s' "${existing_colors[$existing_index]}" | tr '[:upper:]' '[:lower:]')
    label_color=$(printf '%s' "$label_color" | tr '[:upper:]' '[:lower:]')
    current_description="${existing_descriptions[$existing_index]}"
    if [ "$current_color" = "$label_color" ] && [ "$current_description" = "$label_description" ]; then
      printf '[SKIP] %s\n' "$label_name"
      unchanged=$((unchanged + 1))
    else
      printf '[UPDATE] %s\n' "$label_name"
      if [ "$APPLY" -eq 1 ]; then
        if gh label edit "$label_name" --repo "$repo" --color "$label_color" --description "$label_description" >/dev/null 2>&1; then
          updated=$((updated + 1))
        else
          printf '[ERROR] Failed to update %s; check repository write permissions.\n' "$label_name"
          failures=$((failures + 1))
        fi
      else
        updated=$((updated + 1))
      fi
    fi
  done

  for i in "${!existing_names[@]}"; do
    label_name="${existing_names[$i]}"
    index=-1
    for j in "${!CONFIG_NAMES[@]}"; do
      if [ "${CONFIG_NAMES[$j]}" = "$label_name" ]; then
        index="$j"
        break
      fi
    done
    if [ "$index" -lt 0 ]; then
      printf '[PRESERVE] %s\n' "$label_name"
      preserved=$((preserved + 1))
    fi
  done

  printf '\nSummary:\n'
  printf '  Created:   %s\n' "$created"
  printf '  Updated:   %s\n' "$updated"
  printf '  Unchanged: %s\n' "$unchanged"
  printf '  Preserved: %s\n' "$preserved"
  if [ "$failures" -gt 0 ]; then
    printf '  Failed:    %s\n' "$failures"
  fi
  if [ "$APPLY" -eq 0 ]; then
    printf '\nDRY RUN — No changes applied.\n'
  elif [ "$failures" -eq 0 ]; then
    printf '\nSynchronization complete.\n'
  else
    printf '\nSynchronization incomplete; review the errors above.\n'
  fi

  TOTAL_CREATED=$((TOTAL_CREATED + created))
  TOTAL_UPDATED=$((TOTAL_UPDATED + updated))
  TOTAL_UNCHANGED=$((TOTAL_UNCHANGED + unchanged))
  TOTAL_PRESERVED=$((TOTAL_PRESERVED + preserved))
  TOTAL_FAILURES=$((TOTAL_FAILURES + failures))
  [ "$failures" -eq 0 ]
}

if [ "$TARGET_MODE" = "repo" ]; then
  sync_repository "$TARGET_REPO" || :
else
  if ! repositories_json=$(gh repo list "$OWNER" --limit 1000 --json nameWithOwner,owner,isArchived,isFork 2>/dev/null); then
    printf 'Error: Could not list repositories for %s; check authentication and permissions.\n' "$OWNER" >&2
    exit 1
  fi

  REPOSITORIES=()
  while IFS="$(printf '\t')" read -r repo owner archived fork; do
    [ -n "$repo" ] || continue
    reason=$(exclusion_reason "$repo" "$owner" "$archived" "$fork")
    if [ -n "$reason" ]; then
      printf '[EXCLUDE] %s — %s\n' "$repo" "$reason"
      TOTAL_EXCLUDED=$((TOTAL_EXCLUDED + 1))
    else
      REPOSITORIES[${#REPOSITORIES[@]}]="$repo"
    fi
  done < <(printf '%s' "$repositories_json" | yq -p=json -r '.[] | [.nameWithOwner, .owner.login, (.isArchived | tostring), (.isFork | tostring)] | @tsv')

  for repo in "${REPOSITORIES[@]}"; do
    sync_repository "$repo" || :
  done
fi

if [ "$TARGET_MODE" = "all" ]; then
  printf '\nGlobal summary:\n'
  printf '  Created:   %s\n' "$TOTAL_CREATED"
  printf '  Updated:   %s\n' "$TOTAL_UPDATED"
  printf '  Unchanged: %s\n' "$TOTAL_UNCHANGED"
  printf '  Preserved: %s\n' "$TOTAL_PRESERVED"
  printf '  Excluded:  %s\n' "$TOTAL_EXCLUDED"
  printf '  Failed:    %s\n' "$TOTAL_FAILURES"
  printf '  Mode:      %s\n' "$MODE_LABEL"
fi

if [ "$TOTAL_FAILURES" -gt 0 ]; then
  exit 1
fi
