#!/usr/bin/env bash
# reinject.sh — SessionStart hook (matcher "compact"). Its output is added to the context after compaction.
# Silent when no goal-loop project is active.
cat > /dev/null  # hook JSON input, unused
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$here/state.sh"
gl_load || exit 0

{
  echo "## goal-loop: state re-injected after compaction"
  echo "Active project: $gl_dir — $gl_total goal(s). Source of truth: $gl_dir/tasklist.md."
  if [[ -n "$gl_current" ]]; then
    echo "Current goal: $gl_current. Before continuing, re-read $gl_dir/goal_$gl_current.md and the shared rules in tasklist.md, then resume where the checkboxes stop."
    echo
    echo "### Goal $gl_current section in tasklist.md"
    gl_section "$gl_current"
  else
    echo "All goals have an OK review. What remains is to show the final deliverable in the conversation, as prompt_goal.md requires."
  fi
  echo
  echo "### Blockers and notes"
  gl_blockers
} | head -c 8000
exit 0
