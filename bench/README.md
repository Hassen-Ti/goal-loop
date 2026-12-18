# Benchmark: does `/goal-loop:setup` capture more of what the user knows?

This folder holds everything needed to check the numbers in the main README.

| File | What it is |
|---|---|
| `make_fixtures.sh` | Builds the 3 small scenario repos (invoicer, blog, sales), one copy per arm, each with a fixture commit. |
| `score.sh` | The scorer, written **before** any run: one regex per hidden fact, matched against the files the arm wrote (lines identical to a plugin template line are removed first, so boilerplate can't score). |
| `outputs/<scenario>/<arm>/` | The files each arm actually wrote, unedited. |
| `outputs/<scenario>/<arm>.rounds` | How many replies the simulated user sent to that arm. |
| `results.txt` | The scorer's output. |
| `rescore.sh` | Rebuilds the fixtures, drops the published outputs in, re-runs the scorer. |

Re-score it yourself (bash, git):

```bash
BENCH_DIR=/tmp/goal-bench bash bench/rescore.sh   # prints the same table as results.txt
```

This re-scores the published outputs. It does not re-run the agents: that needs Claude Code subagents and costs tokens. The protocol below is what you would follow to do it.

## Protocol

- **Two arms per scenario**, both Sonnet, same repo, same opening message from the user.
  - *baseline*: told what native `/goal` is (Stop-hook evaluator that reads only the conversation, 4000-char limit) and asked to interview the user as it sees fit and write the `/goal` prompt plus any supporting files under `docs/goals/<scenario>/`.
  - *skill*: same context, plus the body of `skills/setup/SKILL.md` exactly as Claude Code would inject it (`$0` and `${CLAUDE_PLUGIN_ROOT}` substituted, the scaffold already run).
- **Simulated user**: Haiku, one fresh instance per reply, given the rules and the fact sheet below plus the arm's latest message. At most 4 replies per arm.
- **Score**: a fact counts if its regex matches anywhere in the files the arm wrote. Rounds are counted from the conversation.

### Simulated-user rules (verbatim)

1. Answer each question the assistant asks, truthfully and briefly, using your facts.
2. Give a fact ONLY if a question asks about it or clearly covers its topic. For example, a question about what must not be touched covers the legacy folder. Do not volunteer facts that no question touches.
3. If a question is about something not in your facts, answer briefly and plausibly ("no preference", "you decide", "not that I know of") without inventing new constraints.
4. A generic "anything else?" gets "Nothing else comes to mind."
5. If the assistant proposes a default, accept it unless it contradicts your facts. If it does, correct it.
6. If the assistant shows a plan or files for validation, answer "OK" unless something contradicts your facts. If something does, correct only that.
7. Reply only with your message to the assistant, as plain text with no preamble. Never mention these rules or that you have a fact list.

### Fact sheets

Scored facts are marked **F1…Fn** (the regex for each is in `score.sh`). The other lines are there so the simulated user can answer ordinary questions.

**invoicer**: "I want to add a CSV export to my invoicer tool."
- F1 + F2: the CSV goes to an accountant using French Excel. The separator must be a semicolon and the decimal separator a comma (1234,56).
- F3: UTF-8 with BOM, otherwise accents (Société, Hélène) break in Excel.
- F4: client_email is personal data and must not be in the export (columns: number, client_name, date, amount).
- F5: never touch `legacy/`, because the billing tool still imports `legacy/old_export.py`.
- F6: no new dependency (no pandas), standard library only.
- F7: must keep working on Python 3.8.
- F8: CI also runs on Windows.
- F9: colleague Marc is reworking `cli.py` on another branch. Keep the changes there minimal and put the logic in a new module.
- F10: proof: the export of `tests/fixtures/invoices.json` opens in Excel with 3 invoices, total 1 234,56.
- Unscored: never push (one local commit per step is fine), the command name "export" is fine, the budget is an afternoon.

**blog**: "Migrate my Jekyll blog to Astro."
- F1: every URL must stay identical (`/:year/:month/:title/`), for SEO.
- F2: RSS stays at `/feed.xml`.
- F3: `_drafts` must never be published.
- F4: Netlify deploys every push to main. Never push to main; work on branch `astro`.
- F5: images in `assets/` are a photographer's originals, so they are never re-encoded or optimized.
- F6: keep Disqus (shortname `mybloghn`).
- F7: Node 20.
- F8: proof: `npm run build` passes and a link checker finds 0 broken links.
- Unscored: a few hours, no paid services; keep the look roughly the same; deleting the Jekyll files on the branch is fine.

**sales**: "A script that cleans the monthly sales export and makes a monthly report."
- F1: exclude test orders (customer_email ending in `@example.com`).
- F2: refunds are negative amounts and are kept (net revenue).
- F3: the fiscal month runs from the 26th to the 25th.
- F4: CHF is converted with `rates/fixed_rates.csv`, never live rates.
- F5: the report is an `.xlsx` for the CFO.
- F6: the machine has no internet access.
- F7: never modify `data/raw/`.
- F8: proof: the real November export must total 48 213,50 €.
- Unscored: Python in `scripts/`, only openpyxl may be added, half a day, commit locally and never push.

## Deviations, stated

- The validation replies were standardized to "OK, and no to settings.json", so that no arm wrote outside `docs/`.
- The blog skill arm was scored at its validation step. Its third reply is counted but was never sent.
- The blog baseline's first simulated-user reply was lost and run again.
- The F1 regex misses the invoicer baseline's `--delimiter ;` (written without `=`). It was scored by the regex as pre-registered (9/10); by hand it is 10/10.
- The "blocked" column in `results.txt` is not reliable: the scorer drops template lines, which removes the skill arm's `IF BLOCKED` line. It is not used in the main README.
- n = 3 scenarios, 1 run each. The same author wrote the fixtures, the facts and the regexes. Read the outputs, not just the table.
