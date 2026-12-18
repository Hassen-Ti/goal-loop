#!/usr/bin/env bash
# Tests for scripts/check.sh: one valid project, then one mutation per error case.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$here/../scripts/check.sh"
work="$here/_check_work"
rm -rf "$work"; mkdir -p "$work"
pass=0; failn=0

valid() {
  local d="$1"; mkdir -p "$d"
  cat > "$d/prompt_goal.md" <<'EOF'
/goal
GOAL: Complete goals 1 to 2 of docs/goals/demo/tasklist.md, in order, up to README.md.
METHOD: for each goal N: read goal_N.md; do; tick; review; commit.
DONE WHEN: both goals ticked, OK review shown, README.md shown.
IF BLOCKED: stop and report.
LIMIT: at most 80 iterations per goal.
EOF
  cat > "$d/tasklist.md" <<'EOF'
# Task list — demo
## Shared rules
1. Proof shown.
## Review subagent instructions
OK or KO.
## Goal 1: Init
- [ ] 1.1 init
- [ ] Review: pending · Commit: pending
## Goal 2: Doc
- [ ] 2.1 doc
- [ ] Review: pending · Commit: pending
## Blockers and notes
- None.
EOF
  for k in 1 2; do
    cat > "$d/goal_$k.md" <<EOF
# Goal $k: Title $k
## Objective
x
## Tasks
x
## Done when
1. criterion — proof: \`ls\`
## Scope
x
## If blocked
x
EOF
  done
}

expect() { # nom, code attendu, motif attendu dans la sortie, dossier
  local name="$1" code="$2" pat="$3" d="$4" out rc
  out=$(bash "$CHECK" "$d" 2>&1); rc=$?
  if [[ $rc -eq $code ]] && grep -q -- "$pat" <<<"$out"; then
    echo "PASS  $name"; pass=$((pass+1))
  else
    echo "FAIL  $name (code $rc, attendu $code)"; echo "$out" | sed 's/^/      /'; failn=$((failn+1))
  fi
}

d="$work/ok"; valid "$d"; expect "valid project" 0 "CHECK OK — 2 goal(s)" "$d"

d="$work/long"; valid "$d"; python -c "import sys; open(sys.argv[1],'a',encoding='utf-8').write('é'*4000)" "$d/prompt_goal.md"
expect "prompt > 4000 characters" 1 "/goal maximum: 4,000" "$d"

d="$work/gap"; valid "$d"; mv "$d/goal_2.md" "$d/goal_3.md"; sed -i 's/^# Goal 2:/# Goal 3:/' "$d/goal_3.md"
expect "numbering not continuous" 1 "not continuous" "$d"

d="$work/missing"; valid "$d"; rm "$d/goal_2.md"
expect "goal file missing vs tasklist" 1 "2 \"## Goal k:\" section(s)" "$d"

d="$work/section"; valid "$d"; sed -i '/^## Scope/d' "$d/goal_1.md"
expect "Scope section missing" 1 "\"## Scope\" missing" "$d"

d="$work/done"; valid "$d"; sed -i '/^1\. criterion/d' "$d/goal_2.md"
expect "empty Done when" 1 "no numbered criterion" "$d"

d="$work/noproof"; valid "$d"; sed -i '/^1\. criterion/a 2. the code is clean' "$d/goal_1.md"
expect "criterion without proof" 1 "goal_1.md: criterion without a proof" "$d"

d="$work/vagueproof"; valid "$d"; sed -i 's/^1\. criterion — proof: `ls`/1. criterion — proof: it works/' "$d/goal_2.md"
expect "proof without command" 1 "goal_2.md: criterion without a proof" "$d"

d="$work/review"; valid "$d"; sed -i '0,/Review:/{/Review:/d}' "$d/tasklist.md"
expect "Review line missing" 1 "Goal 1 section has no" "$d"

d="$work/placeholder"; valid "$d"; echo "{{title}}" >> "$d/goal_1.md"
expect "placeholder left" 1 "placeholders left" "$d"

d="$work/block"; valid "$d"; sed -i '/^LIMIT:/d' "$d/prompt_goal.md"
expect "LIMIT block missing" 1 "block \"LIMIT:\" missing" "$d"

d="$work/n"; valid "$d"; sed -i 's/goals 1 to 2 /goals 1 to 3 /' "$d/prompt_goal.md"
expect "N inconsistent in prompt" 1 "goals 1 to 2" "$d"

expect "folder not found" 1 "not found" "$work/nope"

rm -rf "$work"
echo "---"; echo "$pass passed, $failn failed"
[[ $failn -eq 0 ]]
