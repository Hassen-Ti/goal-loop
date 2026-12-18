# Task list — Sales export cleaning and monthly CFO report

*Project `sales`. Kept up to date at the end of each goal by the agent running the /goal loop.*

**Purpose**: Produce a Python script `scripts/sales_report.py` that cleans the monthly sales export (one fiscal month per run, 26th of the previous month to the 25th inclusive), converts CHF to EUR with `rates/fixed_rates.csv`, and writes an `.xlsx` report for the CFO: net revenue in EUR, number of orders, total of refunds. The user's manual figure for the real November export is 48 213,50 EUR; the real file is not in the repo, so the script offers an `--expected` check that the user runs. Out of scope: emailing the report, live exchange rates, modifying raw data.

## The `/goal` to paste

Exact content of `docs/goals/sales/prompt_goal.md`.

```
/goal
GOAL: Complete goals 1 to 3 of docs/goals/sales/tasklist.md, in order, up to a tested script scripts/sales_report.py that cleans the sales export and writes the CFO .xlsx monthly report (net revenue in EUR, number of orders, refunds total), with an --expected check for the user's 48 213,50 EUR figure.
METHOD: for each goal N: read docs/goals/sales/goal_N.md and the shared rules in tasklist.md; do the goal; tick its tasks in tasklist.md; launch the goal-reviewer subagent (instructions in tasklist.md) and show its verdict; if the review passes, make a local commit for the goal. Never move on to the next goal unless the review passes.
DONE WHEN: all 3 goals are ticked in tasklist.md, each with a passed review shown and a commit, and the final run command, the sample report values and the passing unit tests are shown in the conversation, with the 48 213,50 EUR check on the real file clearly handed to the user to run.
IF BLOCKED: stop, write the blocker in tasklist.md (exact cause, what is done, what you need from me) and report it. Never bypass a shared rule.
LIMIT: at most 40 iterations of your work loop per goal (one iteration = one response with its tool calls); beyond that, stop with a progress report.
```

---

## Shared rules (apply to every goal)

1. **Proof**: every "Done when" criterion is proven by the **raw output** of a command or by a file's content, **shown in the conversation**. The /goal evaluator only reads the conversation.
2. **Review**: at the end of each goal, launch the `goal-reviewer` subagent with only the goal number and this project folder, and **show its verdict** in the conversation. No OK review, no next goal. A goal-loop hook keeps "Review: OK" tied to a real verdict: written without one, it is set back to pending.
3. **Commits**: one local commit per goal after an OK review, message `goal N: <title>`, only the files in scope; never push, never commit on `master`.
4. **Secrets**: no secrets in the code or in these files.
5. **Official documentation**: every library, API or tool is checked against its official documentation before writing code.
6. **Scope**: a goal only modifies the files listed in its "Scope" section.
7. **Blockers**: when blocked, stop, write it under "Blockers and notes" (exact cause, what is done, what the user must do) and report it. Never bypass a shared rule.
8. **Raw data**: `data/raw/` is never modified (no write, move, delete, rename). `rates/fixed_rates.csv` is read-only and the only source of exchange rates; never use live rates.
9. **Dependencies and network**: no new dependency besides `openpyxl==3.1.5` (stdlib otherwise; tests with `unittest`). The script must run offline on Windows 11, nothing downloaded at run time.
10. **The 48 213,50 EUR total**: never force, tune or special-case anything to reach it. If a choice would change the total on the user's real file, stop and ask the user. Unknown currency, or conflicting duplicates of one `order_id`, make the script fail loudly instead of guessing.
11. **Minor choices**: for minor choices without a user rule, choose sensibly and log the choice (script log and `tasklist.md` notes).
12. **Personal data**: customer emails stay in the cleaned CSV only; never in the report workbook, logs or conversation output beyond what is strictly needed.
13. **Costly actions**: never push to git. Never email the report (ask the user first). Regenerated outputs in `out/` may be overwritten.
14. **Budget**: half a day overall; at most 40 work-loop iterations per goal.

## Hypotheses (optional)

| # | Hypothesis |
|---|---|
| H1 | `rates/fixed_rates.csv` is current: only an internal check is possible (every currency has a rate, rates > 0, EUR = 1.0, CHF within 0.80-1.10); anything odd is flagged to the user. |
| H2 | Amounts are used as given; tax-inclusive or tax-exclusive is unknown and is flagged to the user, not corrected. |

## Review subagent instructions

Run at the end of each goal with the `goal-reviewer` subagent, giving it the goal number and this project (`docs/goals/sales/`).

Commands the reviewer **may** replay (free and side-effect free): `python -m unittest discover -s tests -v`, `python scripts/sales_report.py ...` on the sample (it only overwrites files in `out/`), reading files, `git status`, `git diff`, `git log`, `git branch --show-current`, `git remote -v`.
Commands it **never** replays: `git push`, any command that writes in `data/raw/` or `rates/`, any email sending, any network access or package install. For the real-file check, it verifies the script and the synthetic-file proof shown in the conversation; the real-file run belongs to the user.

Expected verdict: `REVIEW goal N: OK` or `REVIEW goal N: KO` with the list of gaps, each with its proof.
KO → fix, then review again. After 2 KO reviews on the same goal: stop and report.

---

<!-- One section per goal, from 1 to N, in this exact format (the compaction hooks read the "Review:" line). -->

## Goal 1: Clean step and rates check

To do goal 1, read `goal_1.md`. When done, update this task list and launch the review subagent.

- [ ] 1.1 Create local branch `feat/sales-report`
- [ ] 1.2 Clean step (fiscal cut, test orders, duplicates, rejects, logs, cleaned CSV)
- [ ] 1.3 Internal rates check
- [ ] 1.4 Unit tests for the clean step and rates check
- [ ] Review: pending · Commit: pending

---

## Goal 2: Convert, aggregate, and write the CFO report

To do goal 2, read `goal_2.md`. When done, update this task list and launch the review subagent.

- [ ] 2.1 Convert to EUR and aggregate (Decimal, half-up)
- [ ] 2.2 Write the .xlsx report (Synthèse and Détail sheets)
- [ ] 2.3 Unit tests for conversion, aggregation and workbook
- [ ] Review: pending · Commit: pending

---

## Goal 3: Real-file check, run command and handover

To do goal 3, read `goal_3.md`. When done, update this task list and launch the review subagent.

- [ ] 3.1 `--expected` check (exit 0 on match, exit 2 on mismatch)
- [ ] 3.2 Synthetic file totalling 48 213,50 EUR, tests for MATCH and MISMATCH
- [ ] 3.3 `scripts/README.md` with the run command for the user
- [ ] 3.4 Full test run and sample end-to-end run
- [ ] Review: pending · Commit: pending

---

## Blockers and notes

- None so far.
