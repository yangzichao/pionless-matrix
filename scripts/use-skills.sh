#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_ROOT="$REPO_ROOT/skills"
INSTALL_DIR="${PIONLESS_INSTALL_DIR:-$HOME/.local/share/pionless-matrix}"
PROJECT_SKILL_DIRS=(".claude/skills" ".agents/skills")
# shellcheck source=lib/skill-bundles.sh
source "$REPO_ROOT/scripts/lib/skill-bundles.sh"

usage() {
  cat <<EOF
Turn skill bundles on or off for one project.

  bash $INSTALL_DIR/scripts/use-skills.sh <bundle>...           turn bundles on
  bash $INSTALL_DIR/scripts/use-skills.sh --remove <bundle>...  turn bundles off
  bash $INSTALL_DIR/scripts/use-skills.sh --all                 turn every bundle on
  bash $INSTALL_DIR/scripts/use-skills.sh --list                show bundles and which are on

  --project DIR  the project (default: git root of the current folder, else the folder)
  --dry-run      print what would change

A bundle is the set of skills whose SKILL.md frontmatter sets metadata.bundle.
Core skills (no bundle) are linked into every host by link-skills.sh. A bundled
skill is linked only into projects that turn its bundle on, as symlinks under
<project>/.claude/skills (Claude Code) and <project>/.agents/skills (Codex and
other hosts). The symlinks are listed in the project's .git/info/exclude, so
they stay out of its git status. Every run that changes links also removes this
project's links whose skill no longer exists or is no longer bundled.
EOF
}

fail() {
  echo "error: $*" >&2
  exit 1
}

MODE=""
DRY_RUN=0
PROJECT_DIR=""
REQUESTED_BUNDLES=()

set_mode() {
  [[ -z "$MODE" || "$MODE" == "$1" ]] || fail "choose one of: <bundle>..., --remove, --all, --list"
  MODE=$1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --remove) set_mode remove ;;
    --all) set_mode all ;;
    --list) set_mode list ;;
    --dry-run) DRY_RUN=1 ;;
    --project) [[ $# -ge 2 ]] || fail "--project needs a folder"; PROJECT_DIR=$2; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "error: unknown argument '$1' (try --help)" >&2; exit 2 ;;
    *) REQUESTED_BUNDLES+=("$1") ;;
  esac
  shift
done
[[ -n "$MODE" ]] || MODE="add"
if [[ "$MODE" == "add" || "$MODE" == "remove" ]]; then
  [[ ${#REQUESTED_BUNDLES[@]} -gt 0 ]] || { usage; exit 2; }
elif [[ ${#REQUESTED_BUNDLES[@]} -gt 0 ]]; then
  fail "--$MODE takes no bundle names"
fi

if [[ -z "$PROJECT_DIR" ]]; then
  PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
fi
[[ -d "$PROJECT_DIR" ]] || fail "$PROJECT_DIR is not a folder"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd -P)"
if [[ "$PROJECT_DIR" == "$(cd "$HOME" && pwd -P)" ]]; then
  fail "the project is your home folder, whose .claude/skills is the global one; run this inside a project"
fi

BUNDLED_SKILL_FOLDERS=()
BUNDLED_SKILL_BUNDLES=()
while IFS= read -r skill_folder; do
  bundle="$(skill_bundle_of "$skill_folder")"
  [[ -n "$bundle" ]] || continue
  BUNDLED_SKILL_FOLDERS+=("$skill_folder")
  BUNDLED_SKILL_BUNDLES+=("$bundle")
done < <(list_skill_folders "$SKILLS_ROOT")
[[ ${#BUNDLED_SKILL_FOLDERS[@]} -gt 0 ]] || fail "no skill in $SKILLS_ROOT sets metadata.bundle"
KNOWN_BUNDLES=()
while IFS= read -r bundle; do
  KNOWN_BUNDLES+=("$bundle")
done < <(printf '%s\n' "${BUNDLED_SKILL_BUNDLES[@]}" | sort -u)

contains_word() {
  local wanted=$1 word
  shift
  for word in "$@"; do
    [[ "$word" == "$wanted" ]] && return 0
  done
  return 1
}

if [[ "$MODE" == "all" ]]; then
  REQUESTED_BUNDLES=("${KNOWN_BUNDLES[@]}")
fi
for bundle in ${REQUESTED_BUNDLES[@]+"${REQUESTED_BUNDLES[@]}"}; do
  contains_word "$bundle" "${KNOWN_BUNDLES[@]}" || fail "no bundle '$bundle'; known bundles: ${KNOWN_BUNDLES[*]}"
done

EXCLUDE_FILE=""
EXCLUDE_PREFIX=""
if git -C "$PROJECT_DIR" rev-parse --git-dir >/dev/null 2>&1; then
  EXCLUDE_FILE="$(git -C "$PROJECT_DIR" rev-parse --path-format=absolute --git-path info/exclude)"
  EXCLUDE_PREFIX="$(git -C "$PROJECT_DIR" rev-parse --show-prefix)"
fi

exclude_from_git() {
  local line="/$EXCLUDE_PREFIX$1"
  [[ -n "$EXCLUDE_FILE" ]] || return 0
  grep -qxF -- "$line" "$EXCLUDE_FILE" 2>/dev/null && return 0
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "would add to $EXCLUDE_FILE: $line"
    return 0
  fi
  mkdir -p "$(dirname "$EXCLUDE_FILE")"
  echo "$line" >> "$EXCLUDE_FILE"
}

stop_excluding_from_git() {
  local line="/$EXCLUDE_PREFIX$1" kept_lines
  [[ -n "$EXCLUDE_FILE" && -f "$EXCLUDE_FILE" ]] || return 0
  grep -qxF -- "$line" "$EXCLUDE_FILE" || return 0
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "would remove from $EXCLUDE_FILE: $line"
    return 0
  fi
  kept_lines="$(grep -vxF -- "$line" "$EXCLUDE_FILE" || true)"
  printf '%s\n' "$kept_lines" > "$EXCLUDE_FILE"
}

link_skill_into_project() {
  local skill_folder=$1 skill_name relative_dir target
  skill_name="$(basename "$skill_folder")"
  for relative_dir in "${PROJECT_SKILL_DIRS[@]}"; do
    target="$PROJECT_DIR/$relative_dir/$skill_name"
    if [[ -e "$target" && ! -L "$target" ]]; then
      echo "skipped $relative_dir/$skill_name: a real folder, not a symlink (move it away to link this one)"
      continue
    fi
    run_or_print mkdir -p "$PROJECT_DIR/$relative_dir"
    run_or_print ln -sfn "$skill_folder" "$target"
    exclude_from_git "$relative_dir/$skill_name"
  done
  [[ $DRY_RUN -eq 1 ]] || echo "linked $skill_name"
}

unlink_from_project() {
  local relative_dir=$1 skill_name=$2 reason=$3
  run_or_print rm "$PROJECT_DIR/$relative_dir/$skill_name"
  stop_excluding_from_git "$relative_dir/$skill_name"
  [[ $DRY_RUN -eq 1 ]] || echo "removed $relative_dir/$skill_name$reason"
}

remove_stale_project_links() {
  local relative_dir existing skill_name
  for relative_dir in "${PROJECT_SKILL_DIRS[@]}"; do
    [[ -d "$PROJECT_DIR/$relative_dir" ]] || continue
    for existing in "$PROJECT_DIR/$relative_dir"/*; do
      link_points_into "$existing" "$REPO_ROOT" || continue
      skill_name="$(basename "$existing")"
      if [[ ! -f "$existing/SKILL.md" ]]; then
        unlink_from_project "$relative_dir" "$skill_name" " (no longer in $REPO_ROOT)"
      elif [[ -z "$(skill_bundle_of "$existing")" ]]; then
        unlink_from_project "$relative_dir" "$skill_name" " (now a core skill, linked globally)"
      fi
    done
  done
}

is_linked_in_project() {
  local skill_name=$1 relative_dir
  for relative_dir in "${PROJECT_SKILL_DIRS[@]}"; do
    link_points_into "$PROJECT_DIR/$relative_dir/$skill_name" "$REPO_ROOT" || return 1
  done
}

print_bundle_status() {
  local bundle index member_names linked_count member_count state skill_name
  echo "project: $PROJECT_DIR"
  for bundle in "${KNOWN_BUNDLES[@]}"; do
    member_names=""
    linked_count=0
    member_count=0
    for index in "${!BUNDLED_SKILL_FOLDERS[@]}"; do
      [[ "${BUNDLED_SKILL_BUNDLES[$index]}" == "$bundle" ]] || continue
      skill_name="$(basename "${BUNDLED_SKILL_FOLDERS[$index]}")"
      member_names="$member_names $skill_name"
      member_count=$((member_count + 1))
      if is_linked_in_project "$skill_name"; then
        linked_count=$((linked_count + 1))
      fi
    done
    if [[ $linked_count -eq 0 ]]; then
      state="off"
    elif [[ $linked_count -eq $member_count ]]; then
      state="on"
    else
      state="partial ($linked_count of $member_count)"
    fi
    printf '  %-12s %-16s%s\n' "$bundle" "$state" "$member_names"
  done
}

if [[ "$MODE" == "list" ]]; then
  print_bundle_status
  exit 0
fi

if [[ "$MODE" != "remove" && "$REPO_ROOT" != "$(cd "$INSTALL_DIR" 2>/dev/null && pwd)" ]]; then
  echo "note: linking from $REPO_ROOT, not the install copy; this project will follow that checkout's branch and edits." >&2
fi

echo "== $PROJECT_DIR"
remove_stale_project_links
for index in "${!BUNDLED_SKILL_FOLDERS[@]}"; do
  contains_word "${BUNDLED_SKILL_BUNDLES[$index]}" "${REQUESTED_BUNDLES[@]}" || continue
  skill_folder="${BUNDLED_SKILL_FOLDERS[$index]}"
  if [[ "$MODE" == "remove" ]]; then
    for relative_dir in "${PROJECT_SKILL_DIRS[@]}"; do
      link_points_into "$PROJECT_DIR/$relative_dir/$(basename "$skill_folder")" "$REPO_ROOT" || continue
      unlink_from_project "$relative_dir" "$(basename "$skill_folder")" ""
    done
  else
    link_skill_into_project "$skill_folder"
  fi
done
