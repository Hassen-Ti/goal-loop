#!/usr/bin/env bash
# precompact.sh — PreCompact hook. Its output becomes an instruction for the compaction summary.
# Silent (exit 0, nothing printed) when no goal-loop project is active. Never blocks.
cat > /dev/null  # hook JSON input, unused
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$here/state.sh"
gl_load || exit 0

if [[ -n "$gl_current" ]]; then
  where="current goal: goal $gl_current of $gl_total (first goal whose review is not OK in tasklist.md)"
else
  where="all $gl_total goals have an OK review; only the final deliverable remains to be shown"
fi

cat <<EOF
A goal-loop /goal loop is running. The summary MUST keep, word for word for paths and verdicts:
- active project: $gl_dir (tasklist.md is the source of truth for state, goal_N.md for content);
- $where;
- the last "REVIEW goal N: OK/KO" verdict shown, and its gaps if it was KO;
- how many KO reviews the current goal has had (2 KO = stop);
- open blockers and any decision made with the user during the loop;
- files changed since the last commit and the proof commands already passed for the current goal.
After compaction, the loop resumes at the current goal, re-reading goal_N.md and the shared rules.
EOF
exit 0
