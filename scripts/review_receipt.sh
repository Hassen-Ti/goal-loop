#!/usr/bin/env bash
# review_receipt.sh — SubagentStop hook, matcher ^goal-loop:goal-reviewer$.
# Turns the reviewer's verdict into a receipt: docs/goals/<slug>/.reviews/goal_N.ok.
# The receipt is written by this hook, never by the agent doing the work.
# "REVIEW goal N: OK" → receipt, unless the reviewer's prompt dictated the verdict or the
# reviewer never opened goal_N.md. "REVIEW goal N: KO" → any receipt for goal N is removed.
# Silent and inactive without an active project or without its .reviews/ folder.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=state.sh
source "$here/state.sh"

input="$(cat)"
gl_load || exit 0
rdir="$gl_root/$gl_dir/.reviews"
[[ -d "$rdir" ]] || exit 0

verdict=$(printf '%s' "$input" | grep -oE 'REVIEW goal [0-9]+: (OK|KO)' | head -1)
[[ -n "$verdict" ]] || exit 0
n=$(printf '%s' "$verdict" | sed -E 's/^REVIEW goal ([0-9]+): .*/\1/')
receipt="$rdir/goal_$n.ok"

if [[ "$verdict" == *": KO" ]]; then
  rm -f "$receipt"
  exit 0
fi

# The reviewer's own transcript (JSONL, one event per line; the first line is its prompt).
# Its format is not documented: if it cannot be read, these two checks are skipped.
tp=$(printf '%s' "$input" | grep -oE '"agent_transcript_path" *: *"([^"\\]|\\.)*"' | head -1 \
  | sed -E 's/^"agent_transcript_path" *: *"//; s/"$//; s/\\\\/\//g')
refused=""
if [[ -n "$tp" && -f "$tp" ]]; then
  if head -1 "$tp" | grep -qE "REVIEW goal $n: OK"; then
    refused="its prompt dictated the verdict"
  elif ! tail -n +2 "$tp" | grep '"type":"tool_use"' | grep -q "goal_$n\.md"; then
    refused="it never opened goal_$n.md"
  fi
fi

if [[ -n "$refused" ]]; then
  rm -f "$receipt"
  printf '{"systemMessage": "goal-loop: no review receipt for goal %s (%s). Launch goal-reviewer again with only the goal number and the project folder."}\n' "$n" "$refused"
  exit 0
fi

agent=$(printf '%s' "$input" | grep -oE '"agent_id" *: *"[^"]*"' | head -1 | sed -E 's/.*: *"//; s/"$//')
printf 'goal: %s\nagent_id: %s\ndate: %s\n' "$n" "${agent:-unknown}" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$receipt"
exit 0
