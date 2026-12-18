#!/usr/bin/env bash
# Tests for the hook scripts (precompact.sh, reinject.sh) with simulated JSON input.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
S="$here/../scripts"
work="$here/_hooks_work"; rm -rf "$work"; mkdir -p "$work/docs/goals/demo"
pass=0; failn=0
PRE='{"session_id":"x","transcript_path":"t","cwd":"c","hook_event_name":"PreCompact","trigger":"auto","custom_instructions":null}'
SS='{"session_id":"x","hook_event_name":"SessionStart","source":"compact"}'

ok() { if eval "$2"; then echo "PASS  $1"; pass=$((pass+1)); else echo "FAIL  $1"; echo "$out" | sed 's/^/      /'; failn=$((failn+1)); fi; }

tasklist() { # $1 = goal 1 review state, $2 = goal 2 review state
cat > "$work/docs/goals/demo/tasklist.md" <<EOF
# Task list — demo
## Shared rules
1. x
## Goal 1: Init
- [x] 1.1 init
- [x] Review: $1 · Commit: done
## Goal 2: Doc
- [ ] 2.1 doc
- [ ] Review: $2 · Commit: pending
---
## Blockers and notes
- Spend: 0 \$
EOF
}

export CLAUDE_PROJECT_DIR="$work"

# 1. No active project → silent, exit 0
out=$(echo "$PRE" | bash "$S/precompact.sh"); rc=$?
ok "precompact silent without .active" '[[ $rc -eq 0 && -z "$out" ]]'
out=$(echo "$SS" | bash "$S/reinject.sh"); rc=$?
ok "reinject silent without .active" '[[ $rc -eq 0 && -z "$out" ]]'

echo demo > "$work/docs/goals/.active"

# 2. Goal 1 not OK yet → current goal = 1
tasklist "pending" "pending"
out=$(echo "$PRE" | bash "$S/precompact.sh"); rc=$?
ok "precompact: current goal = 1" '[[ $rc -eq 0 ]] && grep -q "current goal: goal 1 of 2" <<<"$out"'
out=$(echo "$SS" | bash "$S/reinject.sh")
ok "reinject: goal 1 section" 'grep -q "Current goal: 1" <<<"$out" && grep -q "## Goal 1: Init" <<<"$out" && ! grep -q "## Goal 2" <<<"$out"'

# 3. Goal 1 KO → still goal 1
tasklist "KO (1/2)" "pending"
out=$(echo "$SS" | bash "$S/reinject.sh")
ok "KO review: stays on goal 1" 'grep -q "Current goal: 1" <<<"$out"'

# 4. Goal 1 OK → current goal = 2, blockers re-injected
tasklist "OK" "pending"
out=$(echo "$SS" | bash "$S/reinject.sh")
ok "goal 1 OK: moves to goal 2" 'grep -q "Current goal: 2" <<<"$out" && grep -q "## Goal 2: Doc" <<<"$out"'
ok "blockers and notes re-injected" 'grep -q "Spend: 0" <<<"$out"'

# 5. All OK → final deliverable
tasklist "OK" "OK"
out=$(echo "$SS" | bash "$S/reinject.sh")
ok "all OK: final deliverable reminder" 'grep -q "All goals have an OK review" <<<"$out"'
out=$(echo "$PRE" | bash "$S/precompact.sh")
ok "precompact all OK" 'grep -q "all 2 goals have an OK review" <<<"$out"'

# 6. Size cap
tasklist "pending" "pending"
python -c "import sys; open(sys.argv[1],'a',encoding='utf-8').write('- note '+'x'*20000+chr(10))" "$work/docs/goals/demo/tasklist.md"
out=$(echo "$SS" | bash "$S/reinject.sh"); n=$(printf '%s' "$out" | wc -c)
ok "reinject capped at 8000 bytes ($n)" '[[ $n -ge 7900 && $n -le 8000 ]]'

# 7. .active points to a missing project → silent
echo absent > "$work/docs/goals/.active"
out=$(echo "$SS" | bash "$S/reinject.sh"); rc=$?
ok "missing project: silent" '[[ $rc -eq 0 && -z "$out" ]]'

rm -rf "$work"
echo "---"; echo "$pass passed, $failn failed"
[[ $failn -eq 0 ]]
