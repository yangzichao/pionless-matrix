#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_ROOT="$REPO_ROOT/skills"
DEFAULT_DESTS="$HOME/.claude/skills:$HOME/.agents/skills"
IFS=':' read -r -a DESTINATIONS <<< "${SKILL_LINK_DESTS:-$DEFAULT_DESTS}"
# shellcheck source=lib/skill-bundles.sh
source "$REPO_ROOT/scripts/lib/skill-bundles.sh"

usage() {
  cat <<'EOF'
Symlink every core skill in this repo into the local skill folders agent hosts read.

  bash scripts/link-skills.sh            link (or relink) every core skill
  bash scripts/link-skills.sh --dry-run  print what would change
  bash scripts/link-skills.sh --unlink   remove every symlink that points into this repo

Default destinations:
  ~/.claude/skills  Claude Code
  ~/.agents/skills  Codex and other Agent Skills hosts that read the shared folder
Override with SKILL_LINK_DESTS, a colon-separated list of folders.

A core skill is one whose frontmatter sets no metadata.bundle. Bundled skills
are not linked here; a project turns a bundle on with scripts/use-skills.sh.

Each entry is a symlink into this checkout, so hosts see whatever this checkout
holds right now, including other branches and unfinished edits. For daily use,
run scripts/install-stable-copy.sh instead: it links a clean copy kept on main.
A real (non-symlink) folder with the same name is never replaced; it is reported
and skipped. Symlinks into this repo whose skill no longer exists, or is now in a
bundle, are removed.
EOF
}

INSTALL_DIR="${PIONLESS_INSTALL_DIR:-$HOME/.local/share/pionless-matrix}"
MODE="link"
DRY_RUN=0
for argument in "$@"; do
  case "$argument" in
    --dry-run) DRY_RUN=1 ;;
    --unlink) MODE="unlink" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown argument '$argument' (try --help)" >&2; exit 2 ;;
  esac
done

remove_repo_links_that_are_stale_or_unlinking() {
  local destination=$1 existing skill_name bundle
  [[ -d "$destination" ]] || return 0
  for existing in "$destination"/*; do
    link_points_into "$existing" "$REPO_ROOT" || continue
    skill_name="$(basename "$existing")"
    if [[ "$MODE" == "unlink" ]]; then
      run_or_print rm "$existing"
      echo "removed $skill_name"
    elif [[ ! -f "$existing/SKILL.md" ]]; then
      run_or_print rm "$existing"
      echo "removed $skill_name (no longer in this repo)"
    else
      bundle="$(skill_bundle_of "$existing")"
      if [[ -n "$bundle" ]]; then
        run_or_print rm "$existing"
        echo "removed $skill_name (now in bundle '$bundle'; turn it on per project with use-skills.sh)"
      fi
    fi
  done
}

CORE_SKILL_FOLDERS=()
BUNDLED_SKILL_SUMMARY=()
while IFS= read -r skill_folder; do
  bundle="$(skill_bundle_of "$skill_folder")"
  if [[ -z "$bundle" ]]; then
    CORE_SKILL_FOLDERS+=("$skill_folder")
  else
    BUNDLED_SKILL_SUMMARY+=("$(basename "$skill_folder") ($bundle)")
  fi
done < <(list_skill_folders "$SKILLS_ROOT")

if [[ "$MODE" == "link" && "$REPO_ROOT" != "$(cd "$INSTALL_DIR" 2>/dev/null && pwd)" ]]; then
  echo "note: linking from $REPO_ROOT, not the install copy; hosts will follow this checkout's branch and edits." >&2
  echo "      For daily use run scripts/install-stable-copy.sh." >&2
fi

for destination in "${DESTINATIONS[@]}"; do
  [[ -n "$destination" ]] || continue
  if [[ -L "$destination" ]] && [[ "$(cd "$destination" && pwd -P)" == "$REPO_ROOT"* ]]; then
    echo "error: $destination is itself a symlink into this repo; remove it and re-run." >&2
    exit 1
  fi
  echo "== $destination"
  run_or_print mkdir -p "$destination"

  remove_repo_links_that_are_stale_or_unlinking "$destination"
  [[ "$MODE" == "link" ]] || continue

  for skill_folder in ${CORE_SKILL_FOLDERS[@]+"${CORE_SKILL_FOLDERS[@]}"}; do
    skill_name="$(basename "$skill_folder")"
    target="$destination/$skill_name"
    if [[ -e "$target" && ! -L "$target" ]]; then
      echo "skipped $skill_name: $target is a real folder, not a symlink (move it away to link this one)"
      continue
    fi
    run_or_print ln -sfn "$skill_folder" "$target"
    echo "linked $skill_name"
  done
done

if [[ "$MODE" == "link" && ${#BUNDLED_SKILL_SUMMARY[@]} -gt 0 ]]; then
  echo "== bundled skills, not linked globally"
  printf '%s\n' "${BUNDLED_SKILL_SUMMARY[@]}"
  echo "Turn a bundle on inside a project: bash $REPO_ROOT/scripts/use-skills.sh <bundle>"
fi
