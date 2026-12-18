#!/usr/bin/env bash
# check.sh [project-folder] — checks the consistency of a goal-loop project.
# No argument: the active project (docs/goals/.active in the current project).
# Output: "CHECK OK" (exit 0) or the list of errors (exit 1).
set -uo pipefail
export LC_ALL=C.UTF-8

root="${CLAUDE_PROJECT_DIR:-$PWD}"
dir="${1:-}"
if [[ -z "$dir" ]]; then
  [[ -f "$root/docs/goals/.active" ]] || { echo "CHECK KO"; echo "- no active project (docs/goals/.active missing) and no folder given"; exit 1; }
  dir="$root/docs/goals/$(tr -d '[:space:]' < "$root/docs/goals/.active")"
fi

errors=()
err() { errors+=("$1"); }

[[ -d "$dir" ]] || { echo "CHECK KO"; echo "- folder not found: $dir"; exit 1; }
tl="$dir/tasklist.md"
pg="$dir/prompt_goal.md"
[[ -f "$tl" ]] || err "tasklist.md missing"
[[ -f "$pg" ]] || err "prompt_goal.md missing"

# 1. Goal files present, continuous numbering
nums=$(ls "$dir" | sed -n 's/^goal_\([0-9][0-9]*\)\.md$/\1/p' | sort -n)
n=$(echo "$nums" | grep -c . || true)
if [[ "$n" -eq 0 ]]; then
  err "no goal_N.md file"
else
  expected=$(seq 1 "$n")
  [[ "$nums" == "$expected" ]] || err "goal_N.md numbering is not continuous: $(echo $nums) (expected 1 to $n)"
fi

# 2. Each goal_N.md: title, required sections, non-empty "Done when"
for k in $nums; do
  f="$dir/goal_$k.md"
  head -1 "$f" | grep -q "^# Goal $k:" || err "goal_$k.md: the first line must be \"# Goal $k: <title>\""
  for s in "Objective" "Tasks" "Done when" "Scope" "If blocked"; do
    grep -q "^## $s" "$f" || err "goal_$k.md: section \"## $s\" missing"
  done
  crit=$(awk '/^## Done when/{on=1;next} /^## /{on=0} on && /^[0-9]+\./' "$f")
  [[ -n "$crit" ]] || err "goal_$k.md: \"Done when\" has no numbered criterion (1. …)"
  # Every criterion must name its proof: "proof:" followed by a `command` or `file`.
  while IFS= read -r c; do
    [[ -z "$c" ]] && continue
    [[ "$c" =~ proof:.*\`[^\`]+\` ]] || err "goal_$k.md: criterion without a proof (expected \"— proof: \`command or file\` → expected result\"): ${c:0:80}"
  done <<< "$crit"
done

# 3. tasklist.md: one section per goal, each with its Review line
if [[ -f "$tl" ]]; then
  tnums=$(sed -n 's/^## Goal \([0-9][0-9]*\):.*/\1/p' "$tl")
  tn=$(echo "$tnums" | grep -c . || true)
  [[ "$tn" -eq "$n" ]] || err "tasklist.md: $tn \"## Goal k:\" section(s) for $n goal_N.md file(s)"
  [[ "$tnums" == "$nums" ]] || [[ "$tn" -ne "$n" ]] || err "tasklist.md: section numbers ($(echo $tnums)) ≠ files ($(echo $nums))"
  for k in $tnums; do
    awk -v k="$k" '$0 ~ "^## Goal "k":"{on=1;next} /^## /{on=0} on' "$tl" | grep -q "Review:" \
      || err "tasklist.md: the Goal $k section has no \"- [ ] Review: …\" line"
  done
  grep -q "^## Shared rules" "$tl" || err "tasklist.md: section \"## Shared rules\" missing"
  grep -q "^## Review subagent instructions" "$tl" || err "tasklist.md: section \"## Review subagent instructions\" missing"
  grep -q "^## Blockers and notes" "$tl" || err "tasklist.md: section \"## Blockers and notes\" missing"
fi

# 4. prompt_goal.md: ≤ 4,000 characters, the 5 blocks, consistent with N
if [[ -f "$pg" ]]; then
  chars=$(wc -m < "$pg" | tr -d ' ')
  [[ "$chars" -le 4000 ]] || err "prompt_goal.md: $chars characters (/goal maximum: 4,000)"
  for b in "GOAL:" "METHOD:" "DONE WHEN:" "IF BLOCKED:" "LIMIT:"; do
    grep -q "^$b" "$pg" || err "prompt_goal.md: block \"$b\" missing"
  done
  [[ "$n" -eq 0 ]] || grep -q "goals 1 to $n " "$pg" || err "prompt_goal.md: must target \"goals 1 to $n\""
fi

# 5. No placeholder left
left=$(grep -l "{{" "$dir"/*.md 2>/dev/null | xargs -r -n1 basename | tr '\n' ' ')
[[ -z "$left" ]] || err "{{…}} placeholders left in: $left"

if [[ ${#errors[@]} -eq 0 ]]; then
  echo "CHECK OK — $n goal(s), prompt_goal.md ${chars:-?} characters"
  exit 0
fi
echo "CHECK KO — ${#errors[@]} error(s):"
printf -- '- %s\n' "${errors[@]}"
exit 1
