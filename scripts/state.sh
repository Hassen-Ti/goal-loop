#!/usr/bin/env bash
# state.sh — helpers shared by the hooks: find the active project and the current goal.
# The current goal is COMPUTED from tasklist.md (first "## Goal k:" section whose
# "Review:" line does not say OK). No other memory.

gl_root="${CLAUDE_PROJECT_DIR:-$PWD}"
gl_active_file="$gl_root/docs/goals/.active"

# Returns 1 (stay silent) when there is no usable active project.
gl_load() {
  [[ -f "$gl_active_file" ]] || return 1
  gl_slug="$(tr -d '[:space:]' < "$gl_active_file")"
  [[ -n "$gl_slug" ]] || return 1
  gl_dir="docs/goals/$gl_slug"
  gl_tl="$gl_root/$gl_dir/tasklist.md"
  [[ -f "$gl_tl" ]] || return 1
  gl_total=$(grep -c '^## Goal [0-9][0-9]*:' "$gl_tl" || true)
  gl_current=$(awk '
    /^## Goal [0-9]+:/ { if (k != "" && !ok) { print k; found=1; exit } ; k=$3; sub(/:$/, "", k); ok=0; next }
    /^## / { if (k != "" && !ok) { print k; found=1; exit } ; k=""; next }
    k != "" && /Review: *OK/ { ok=1 }
    END { if (!found && k != "" && !ok) print k }
  ' "$gl_tl")
  return 0
}

# Full section of goal k in tasklist.md.
gl_section() {
  awk -v k="$1" '$0 ~ "^## Goal "k":"{on=1; print; next} /^## /{on=0} on' "$gl_tl"
}

gl_blockers() {
  awk '/^## Blockers and notes/{on=1; next} /^## /{on=0} on' "$gl_tl"
}
