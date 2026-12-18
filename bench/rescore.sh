#!/usr/bin/env bash
# Re-scores the published outputs: rebuilds the fixture repos, drops each arm's files
# (bench/outputs/<scenario>/<arm>/) into its repo, then runs the pre-registered scorer.
# Usage: BENCH_DIR=/some/empty/dir bash bench/rescore.sh   → should print results.txt
set -euo pipefail
H="$(cd "$(dirname "$0")" && pwd)"
export BENCH_DIR="${BENCH_DIR:-$PWD/bench-work}"
bash "$H/make_fixtures.sh" > /dev/null
for s in invoicer blog sales; do
  for a in baseline skill; do
    d="$BENCH_DIR/runs/$s/$a/docs/goals/$s"; mkdir -p "$d"
    cp -r "$H/outputs/$s/$a/." "$d/"
    cp "$H/outputs/$s/$a.rounds" "$BENCH_DIR/runs/$s/$a.rounds"
  done
done
bash "$H/score.sh"
