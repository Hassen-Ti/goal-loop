# Task list — invoicer CSV export

*Project `invoicer`. Kept up to date at the end of each goal by the agent running the /goal loop.*

**Purpose**: add a CSV export to the invoicer tool: an `export` subcommand in `invoicer/cli.py`, backed by a new module `invoicer/export.py`, that writes `number;client_name;date;amount` for an accountant opening it in French Excel (separator `;`, decimal comma, UTF-8 with BOM, no `client_email`). Out of scope: any change to `legacy/`, to `render`, to the model, new dependencies, pushing.

## The `/goal` to paste

Exact content of `docs/goals/invoicer/prompt_goal.md`.

```
/goal
GOAL: Complete goals 1 to 2 of docs/goals/invoicer/tasklist.md, in order, up to a working `python -m invoicer export tests/fixtures/invoices.json -o <file>` producing an Excel-FR-ready CSV (`;`, decimal comma, UTF-8 BOM, no email, total 1234,56).
METHOD: for each goal N: read docs/goals/invoicer/goal_N.md and the shared rules in tasklist.md; do the goal; tick its tasks in tasklist.md; launch the goal-reviewer subagent (instructions in tasklist.md) and show its verdict; if the review passes, make a local commit for the goal on branch feat/csv-export (never push, never touch legacy/). Never move on to the next goal unless the review passes.
DONE WHEN: all 2 goals are ticked in tasklist.md, each with a passed review shown and a commit, and the export of tests/fixtures/invoices.json (BOM bytes, 3 rows with decimal commas, no email, sum 1234.56, green `python -m pytest -q`) is shown in the conversation.
IF BLOCKED: stop, write the blocker in tasklist.md (exact cause, what is done, what you need from me) and report it. Never bypass a shared rule.
LIMIT: at most 80 iterations of your work loop per goal (one iteration = one response with its tool calls); beyond that, stop with a progress report.
```

---

## Shared rules (apply to every goal)

1. **Proof**: every "Done when" criterion is proven by the **raw output** of a command or by a file's content, **shown in the conversation**. The /goal evaluator only reads the conversation.
2. **Review**: at the end of each goal, launch the `goal-reviewer` subagent with only the goal number and this project folder, and **show its verdict** in the conversation. No OK review, no next goal. A goal-loop hook keeps "Review: OK" tied to a real verdict: written without one, it is set back to pending.
3. **Commits**: one local commit per goal after an OK review, message `goal N: <title>`, only the files in scope; never push, never commit on main/master (work on branch `feat/csv-export`).
4. **Secrets**: no secrets in the code or in these files.
5. **Official documentation**: every library, API or tool is checked against its official documentation before writing code (here: the Python 3.8 standard library `csv` and `decimal` docs).
6. **Scope**: a goal only modifies the files listed in its "Scope" section.
7. **Blockers**: when blocked, stop, write it under "Blockers and notes" (exact cause, what is done, what the user must do) and report it. Never bypass a shared rule.
8. **Never touch `legacy/`** (including `legacy/old_export.py`): the billing tool still imports it.
9. **`invoicer/cli.py` stays minimal**: only register the `export` subcommand (a colleague is reworking this file on another branch). No reformatting, no refactor.
10. **No new dependency**: standard library only (no pandas). `pyproject.toml` is not modified.
11. **Personal data**: `client_email` must never appear in the export, in tests output, or in logs shown.
12. **Compatibility**: Python 3.8 and Windows + Linux (CI matrix); no OS-specific code, no 3.9+ syntax or APIs. Check command: `python -m pytest -q`; no linter required.
13. **Decisions delegated to the agent**: command name, output path default, stage order. If a non-listed choice comes up, take the sensible default, note it under "Blockers and notes", and keep going. Real blockers still follow rule 7.
14. **Budget**: one afternoon, no money involved, nothing paid. Never push.

## Review subagent instructions

Run at the end of each goal with the `goal-reviewer` subagent, giving it the goal number and this project (`docs/goals/invoicer/`).

Commands the reviewer **may** replay (free and side-effect free): `python -m pytest -q`, reading files, `git status`, `git diff`, `git diff --stat`, the `python -c` proof snippets of the goal (they only write a temporary csv in the repo root; delete it afterwards).
Commands it **never** replays: `git push` or anything touching a remote, `pip install` of a new package, any write inside `legacy/` — for those, it checks the files produced and the output shown in the conversation. It also checks that `legacy/`, `invoicer/models.py`, `tests/fixtures/` and `pyproject.toml` are unchanged.

Expected verdict: `REVIEW goal N: OK` or `REVIEW goal N: KO` with the list of gaps, each with its proof.
KO → fix, then review again. After 2 KO reviews on the same goal: stop and report.

---

<!-- One section per goal, from 1 to N, in this exact format (the compaction hooks read the "Review:" line). -->

## Goal 1: CSV export module

To do goal 1, read `goal_1.md`. When done, update this task list and launch the review subagent.

- [ ] 1.1 Create `invoicer/export.py` with `export_csv(invoices, path)`
- [ ] 1.2 Create `tests/test_export.py` covering BOM, header, decimal comma, accents, no email, total
- [ ] Review: pending · Commit: pending

---

## Goal 2: `export` subcommand and final proof

To do goal 2, read `goal_2.md`. When done, update this task list and launch the review subagent.

- [ ] 2.1 Register the `export` subcommand in `invoicer/cli.py` (minimal diff)
- [ ] 2.2 Add the CLI test in `tests/test_cli.py`
- [ ] 2.3 Document the command in `README.md`
- [ ] Review: pending · Commit: pending

---

## Blockers and notes

- None so far.
