#!/usr/bin/env bash
# review_guard.sh pre|post — keeps "Review: OK" in tasklist.md tied to a real review.
#   pre  (PreToolUse Edit|Write|Bash): denies any write into .reviews/ (receipts are the hook's).
#   post (PostToolUse Edit|Write|Bash): checks the STATE of tasklist.md after the tool ran,
#        so it also catches changes made through the shell. A goal marked "Review: OK"
#        without its receipt is set back to "pending" and Claude is told why.
# Silent and inactive without an active project or without its .reviews/ folder.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=state.sh
source "$here/state.sh"

mode="${1:-post}"
input="$(cat)"
gl_load || exit 0
rdir="$gl_root/$gl_dir/.reviews"
[[ -d "$rdir" ]] || exit 0

if [[ "$mode" == "pre" ]]; then
  target=$(printf '%s' "$input" | grep -oE '"(file_path|command)" *: *"([^"\\]|\\.)*"' | head -1)
  if printf '%s' "$target" | grep -q '\.reviews'; then
    printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"goal-loop: .reviews/ holds the review receipts and is written only by the goal-loop hook when goal-reviewer returns its verdict. Launch goal-reviewer instead."}}'
  fi
  exit 0
fi

# post: one pass over tasklist.md, resetting unbacked OKs.
tmp="$gl_tl.goal-loop.tmp"
reset=$(awk -v rdir="$rdir" -v out="$tmp" '
  /^## Goal [0-9]+:/ { k=$3; sub(/:$/, "", k) }
  /^## / && !/^## Goal [0-9]+:/ { k="" }
  k != "" && /Review: *OK/ {
    f = rdir "/goal_" k ".ok"
    if ((getline line < f) <= 0) { sub(/Review: *OK/, "Review: pending"); sub(/\[[xX]\]/, "[ ]"); r = r " " k }
    close(f)
  }
  { print > out }
  END { print r }' "$gl_tl")
if [[ -n "${reset// /}" ]]; then
  cat "$tmp" > "$gl_tl"; rm -f "$tmp"
  goals=$(echo $reset | sed 's/ /, /g')
  printf '{"decision":"block","reason":"goal-loop: tasklist.md marked goal %s as Review: OK without a review receipt, so it was set back to pending. Only a goal-reviewer verdict REVIEW goal N: OK creates the receipt. Launch goal-reviewer with the goal number and the project folder, show its verdict, then mark the goal."}\n' "$goals"
  exit 0
fi
rm -f "$tmp"
exit 0
