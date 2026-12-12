# Helpers shared by link-skills.sh and use-skills.sh. Source this file; it only defines functions.
# Written for the bash 3.2 that ships with macOS: no associative arrays, no mapfile.

# Prints each skill folder under the given skills root, one per line, sorted.
list_skill_folders() {
  local skills_root=$1
  find "$skills_root" -mindepth 2 -maxdepth 2 -name SKILL.md | sort | while IFS= read -r skill_md; do
    dirname "$skill_md"
  done
}

# Prints the skill's metadata.bundle from its SKILL.md frontmatter, or nothing for a core skill.
skill_bundle_of() {
  local skill_md="$1/SKILL.md"
  [[ -f "$skill_md" ]] || return 0
  awk -v quote="'" '
    NR == 1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    /^metadata:[[:space:]]*$/ { in_metadata = 1; next }
    /^[^[:space:]]/ { in_metadata = 0 }
    in_metadata && /^[[:space:]]+bundle:/ {
      value = $0
      sub(/^[[:space:]]+bundle:[[:space:]]*/, "", value)
      gsub(/"/, "", value)
      gsub(quote, "", value)
      gsub(/[[:space:]]/, "", value)
      print value
      exit
    }
  ' "$skill_md"
}

# True when the path is a symlink whose target lies inside the given repo.
link_points_into() {
  local link_path=$1 repo_root=$2 target
  [[ -L "$link_path" ]] || return 1
  target="$(readlink "$link_path")"
  [[ "$target" == "$repo_root"/* ]]
}

# Runs the command, or only prints it when the caller set DRY_RUN=1.
run_or_print() {
  if [[ "${DRY_RUN:-0}" -eq 1 ]]; then
    echo "would run: $*"
  else
    "$@"
  fi
}
