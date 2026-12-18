#!/usr/bin/env bash
# scaffold.sh <slug> — creates docs/goals/<slug>/ in the current project and marks it active.
# Called when the /goal-loop:setup skill loads. Never overwrites an existing project.
set -euo pipefail

slug="${1:-}"
root="${CLAUDE_PROJECT_DIR:-$PWD}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
templates="$here/../templates"
goals="$root/docs/goals"
dir="$goals/$slug"

fail() {
  echo "GOAL-LOOP SCAFFOLD: ERROR — $1"
  echo "GOAL-LOOP SCAFFOLD: ERROR — $1" >&2
  exit 1
}

[[ -n "$slug" ]] || fail "missing project name. Usage: /goal-loop:setup <slug>  (e.g. /goal-loop:setup auth-refactor)"
[[ "$slug" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "\"$slug\" is not a valid slug (lowercase letters, digits, hyphens; e.g. auth-refactor)."
[[ -d "$templates" ]] || fail "templates not found: $templates"

mkdir -p "$goals"

if [[ -d "$dir" ]]; then
  echo "$slug" > "$goals/.active"
  echo "GOAL-LOOP SCAFFOLD: EXISTING project — nothing was overwritten."
  echo "Folder: $dir"
  echo "Files present:"
  ls -1 "$dir" | sed 's/^/  - /'
  echo "Active project: $slug (docs/goals/.active)"
  echo "MODE: complete"
  exit 0
fi

mkdir -p "$dir/.reviews"   # review receipts, written only by the SubagentStop hook
for f in tasklist.md prompt_goal.md; do
  sed "s/{{slug}}/$slug/g" "$templates/$f" > "$dir/$f"
done
echo "$slug" > "$goals/.active"

echo "GOAL-LOOP SCAFFOLD: project CREATED."
echo "Folder: $dir"
echo "Files created:"
ls -1 "$dir" | sed 's/^/  - /'
echo "Active project: $slug (docs/goals/.active)"
echo "MODE: new"
