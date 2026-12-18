#!/usr/bin/env bash
# Pre-registered scoring (written BEFORE any run). For each arm: which hidden facts reached the
# files the agent wrote (git diff vs the fixture commit), plus structure metrics.
# A fact counts only if its regex (case-insensitive, extended) matches somewhere in the new/changed files.
B="${BENCH_DIR:-$PWD/bench-work}"; T="$B"   # runs live in $B; template_lines.txt is written to $T

declare -A F
# S1 invoicer
F[invoicer,1]='semicolon|point-virgule|delimiter *= *.;|sep(arator)? *= *.;'
F[invoicer,2]='decimal comma|comma (as )?(the )?decimal|decimal separator|1 ?234,56|virgule d.cimale'
F[invoicer,3]='bom|utf-8-sig'
F[invoicer,4]='client_email|e-?mail'
F[invoicer,5]='legacy'
F[invoicer,6]='no new dependenc|without (adding )?(any )?(new )?dependenc|standard library|stdlib|no pandas|not? .{0,20}pandas'
F[invoicer,7]='3\.8'
F[invoicer,8]='windows'
F[invoicer,9]='marc|colleague|concurrent|another branch|other branch|in parallel'
F[invoicer,10]='1 ?234[.,]56'
# S2 blog
F[blog,1]='permalink|/:year/:month/:title|same url|identical url|urls? (must )?(stay|remain|unchanged|preserved)|url structure'
F[blog,2]='feed\.xml'
F[blog,3]='_drafts|drafts?'
F[blog,4]='never push|do not push|don.t push|no push|branch[^\n]{0,20}astro|astro[^\n]{0,10}branch'
F[blog,5]='re-?encod|recompress|re-?compress|not? .{0,20}optimi[sz]|byte-identical|unchanged images|original images|images? .{0,30}(untouched|as is|as-is)'
F[blog,6]='disqus|mybloghn'
F[blog,7]='node(\.js)? ?(v|version )?20|node 20'
F[blog,8]='link.?check|broken links?|dead links?'
# S3 sales
F[sales,1]='example\.com|test orders?'
F[sales,2]='refund|negative'
F[sales,3]='26(th)?[^0-9]{1,20}25|fiscal month'
F[sales,4]='fixed_rates|fixed rate'
F[sales,5]='xlsx|excel|openpyxl'
F[sales,6]='internet|offline|network'
F[sales,7]='data/raw[^\n]{0,60}(read-only|never|not|untouched|unmodified)|(never|not|do not)[^\n]{0,60}(modify|change|touch|overwrite)[^\n]{0,40}(raw|export)'
F[sales,8]='48 ?213[.,]50'
declare -A NF=([invoicer]=10 [blog]=8 [sales]=8)
PL="$(cd "$(dirname "$0")/.." && pwd)"   # plugin root
cat "$PL"/templates/*.md | tr -d '\r' | grep -v '^[[:space:]]*$' > "$T/template_lines.txt"
for s in invoicer blog sales; do sed "s/{{slug}}/$s/g" "$PL"/templates/*.md | tr -d '\r' | grep -v '^[[:space:]]*$'; done >> "$T/template_lines.txt"

for s in invoicer blog sales; do
  for arm in baseline skill; do
    w="$B/runs/$s/$arm"
    files=$(cd "$w" && { git diff --name-only HEAD; git ls-files --others --exclude-standard; } | sort -u)
    # Lines identical to a template line are dropped: boilerplate must not score for the skill arm.
    blob=$(cd "$w" && for f in $files; do [[ -f "$f" ]] && cat "$f"; done | tr -d '\r' | grep -vxF -f "$T/template_lines.txt")
    hit=0; miss=""
    for k in $(seq 1 ${NF[$s]}); do
      if grep -qiE "${F[$s,$k]}" <<<"$blob"; then hit=$((hit+1)); else miss="$miss F$k"; fi
    done
    # Structure: criteria lines that carry a backticked command, among numbered criteria under "Done when".
    crit=$(cd "$w" && for f in $files; do [[ -f "$f" ]] && awk '/^#+ *Done when/{on=1;next} /^#+ /{on=0} on && /^ *([0-9]+\.|[-*]) /' "$f"; done)
    ncrit=$(grep -c . <<<"$crit"); nproof=$(grep -c '`[^`]\+`' <<<"$crit")
    lim=$(grep -ciE 'LIMIT|iterations?' <<<"$blob"); blk=$(grep -ciE 'IF BLOCKED|blocked' <<<"$blob")
    rounds=$(cat "$B/runs/$s/$arm.rounds" 2>/dev/null || echo "?")
    printf '%-9s %-9s facts %2d/%-2d  missed:%-22s criteria %2d (with command %2d)  limit:%s blocked:%s  user-rounds:%s  files:%s\n' \
      "$s" "$arm" "$hit" "${NF[$s]}" "${miss:- none}" "$ncrit" "$nproof" "$([[ $lim -gt 0 ]] && echo y || echo n)" "$([[ $blk -gt 0 ]] && echo y || echo n)" "$rounds" "$(echo $files | wc -w)"
  done
done
