# goal-loop

**Write a `/goal` that an agent can actually finish, and prove it finished.**

goal-loop is a Claude Code plugin for the native `/goal` command. Before the loop starts, it runs a short interview to pull out what you know but wouldn't think to say. It then turns your answers into N small goals, each with a pass condition a script can check. During the loop, a fresh-context subagent reviews every goal, and the loop state survives compaction.

```
/goal-loop:setup auth-refactor
```

## Why

A `/goal` loop fails in predictable ways. Each mechanism here targets one of them:

| What goes wrong in a long agent loop | What goal-loop does about it |
|---|---|
| The finish line is vague, so the agent stops too early or never stops. | Question 1 (finish line) and question 2 (*your* proof) become the last goal's "Done when". |
| "Done" can't be proven. The `/goal` evaluator only reads the conversation: no files, no terminal. | Every criterion must read `N. <criterion> — proof: \`<command>\` → <expected result>`. `check.sh` refuses the draft until each criterion has a proof. |
| The agent touches what it shouldn't, re-runs a paid or irreversible command, or guesses a decision that is yours. | Questions 3, 6 and 8 become shared rules and "never replay" lists. Anything filled in without your words is shown to you as an **Assumption** before the loop starts. |
| The agent grades its own work. | Each goal ends with `goal-reviewer`, a read-only subagent with a fresh context that returns `REVIEW goal N: OK` or `KO` with evidence. No OK, no next goal. |
| The agent writes "Review: OK" itself. | A hook resets any unbacked `Review: OK` to `pending`. A real OK leaves a receipt, and only a reviewer that actually opened `goal_N.md` and reached OK on its own can produce one. |
| Context fills up and compaction drops the plan. | `tasklist.md` is the loop's memory. A `PreCompact` hook tells the summary what to keep, and a `SessionStart(compact)` hook re-injects the current goal and its blockers. |
| One huge prompt goes over the 4,000-character `/goal` limit. | A short `prompt_goal.md` (the common thread) plus N self-contained `goal_N.md` files. `check.sh` enforces the limit. |

## The method: 10 questions, then what you didn't mention

The hard part is not the format. It's **what you know but wouldn't think to say**. The setup skill works like a careful colleague:

1. **It reads the repo first** (README, manifests, CI, tests, `git log`), so it never asks what it can read.
2. **It asks 10 questions in one message**: finish line, your proof, off-limits, ground truth, stages, costly actions, unknowns, your decisions, how it runs, budget. Answer briefly, or skip any with `-`.
3. **It scans for what you didn't mention.** It checks your answers against a coverage list: personal data, quality bar, platforms, audience, rollback, CI, other people on the same files, and repo facts you didn't bring up. It also looks for contradictions. Then it asks **one** follow-up round of at most 5 questions, the ones with the biggest consequences.
4. **It drafts everything** and runs `check.sh` until `CHECK OK`.
5. **It runs one validation round**: the goals table, plus the list of assumptions it made on your behalf. You correct them or answer OK.

A typical first-draft `/goal` (illustrative), then the one the setup produced for the same task in the benchmark:

```
/goal Add a CSV export to invoicer. Make sure it works well and is tested.
```

```
/goal
GOAL: Complete goals 1 to 2 of docs/goals/invoicer/tasklist.md, in order, up to a working `python -m invoicer export tests/fixtures/invoices.json -o <file>` producing an Excel-FR-ready CSV (`;`, decimal comma, UTF-8 BOM, no email, total 1234,56).
METHOD: for each goal N: read docs/goals/invoicer/goal_N.md and the shared rules in tasklist.md; do the goal; tick its tasks in tasklist.md; launch the goal-reviewer subagent and show its verdict; if the review passes, make a local commit for the goal on branch feat/csv-export (never push, never touch legacy/). Never move on to the next goal unless the review passes.
DONE WHEN: all 2 goals are ticked in tasklist.md, each with a passed review shown and a commit, and the export of tests/fixtures/invoices.json (BOM bytes, 3 rows with decimal commas, no email, sum 1234.56, green `python -m pytest -q`) is shown in the conversation.
IF BLOCKED: stop, write the blocker in tasklist.md (exact cause, what is done, what you need from me) and report it. Never bypass a shared rule.
LIMIT: at most 80 iterations of your work loop per goal; beyond that, stop with a progress report.
```

Nothing in the second version was invented: the `;` separator, the BOM, "no email", "never touch legacy/" and the 1 234,56 total all come from the user's answers. Behind it, the two goal files carry 13 "Done when" criteria, each with its proof command.

## Install

```
/plugin marketplace add Hassen-Ti/goal-loop
/plugin install goal-loop@hassen-goal-loop
```

To try it without installing, from a local clone: `claude --plugin-dir ./goal-loop`.

It requires a Claude Code version with the native `/goal` command, and `bash` (on Windows, Git for Windows' Bash).

## Usage

1. In your project, run `/goal-loop:setup <slug>`, for example `/goal-loop:setup auth-refactor`.
   - It creates `docs/goals/<slug>/` right away and points `docs/goals/.active` at it. An existing project is completed, never overwritten.
   - It runs the interview, writes the files, and runs `check.sh` until `CHECK OK`.
   - At validation, it offers to write `"autoCompactWindow": 350000` in the project's `.claude/settings.json`, and writes it only on an explicit yes. Otherwise, use `/autocompact 350k`.
2. Paste the `/goal …` block shown at the end. Each goal then runs through the same steps: read `goal_N.md`, do it, tick it, run `goal-reviewer`, show the verdict, commit, move to the next goal.

What you get:

```
docs/goals/<slug>/
├── prompt_goal.md   # the /goal to paste (≤ 4,000 chars, 5 blocks)
├── tasklist.md      # memory: shared rules, review instructions, checkboxes, blockers
├── goal_1.md        # Objective · Context · Tasks · Done when (with proofs) · Scope · If blocked
└── goal_N.md
```

## When to use it, and when not

Use it when:
- the work takes more than one sitting, or more than one context window;
- "done" can be checked by a command (tests, a build, an output, a file);
- you have constraints an agent would not guess (data that can't be touched, a colleague on the same file, a client's format).

Skip it when:
- the task fits in one prompt and one look. The interview costs 2 to 3 round trips, which can be more than the task itself.
- the work is exploratory with no checkable outcome. You can't write a proof for "find a good design".
- you want a quick fire-and-forget loop on a single prompt (see below).

## Which plugin do I want?

| You want… | Use |
|---|---|
| To re-feed the same prompt until the agent says it's done, with nothing to set up | **ralph-loop** |
| Persistent planning files that the agent keeps updated as it works | **planning-with-files** |
| A `/goal` built from a structured interview, with provable criteria for each goal, an independent reviewer the agent can't bypass by editing a file, and state that survives compaction | **goal-loop** |
| A single short objective with an obvious check | native `/goal` alone |

They don't conflict. goal-loop only writes files under `docs/goals/`, and its hooks do nothing when no goal-loop project is active.

## Benchmark: does the interview capture more of what matters?

This is a small A/B test, run once. The numbers show what happened; they don't prove a general effect. Everything is in [`bench/`](bench/): the fixtures, the pre-registered scorer, the fact sheets, and every file each arm wrote. `bash bench/rescore.sh` rebuilds the table below from those files.

**Setup.** We used three toy repos, each with a short request and a list of constraints known only to the user ("hidden facts"):

| Repo | Request | Hidden facts |
|---|---|---|
| `invoicer` | add a CSV export | 10, e.g. French Excel needs `;` and a decimal comma, never touch `legacy/`, a colleague is editing `cli.py` |
| `blog` | migrate Jekyll to Astro | 8, e.g. same URLs, RSS at `/feed.xml`, never re-encode images, the proof is a link checker |
| `sales` | build a monthly report script | 8, e.g. exclude `@example.com` test orders, fiscal month 26th–25th, the real total is 48 213,50 € |

Each repo was set up twice:
- **baseline**: "write the best `/goal` for this", with no plugin;
- **skill**: the `setup` skill's instructions.

Both arms ran on Sonnet. They answered to the same simulated user, a Haiku model holding the hidden facts, with strict rules: answer only what is asked, volunteer nothing, accept any default that doesn't contradict the facts. Each arm got at most 4 user replies. The scoring was written before any run: one regex per fact, matched against the files the arm wrote, with template boilerplate removed so that it can't score.

**Results**

| Repo | Baseline facts | Skill facts | Baseline user replies | Skill user replies |
|---|---|---|---|---|
| invoicer | 9/10* | 10/10 | 1 | 2 |
| blog | 6/8 | 8/8 | 1 | 3 |
| sales | 8/8 | 8/8 | 1 | 3 |
| **total** | **23/26** | **26/26** | **3** | **8** |

\* This is a regex false negative: the baseline does specify `;` (`--delimiter ;`), so by hand it scores 10/10, or 24/26 in total.

**What the numbers say, and what they don't**

- **The baseline is strong.** On `invoicer` and `sales` it asked good questions on its own (BOM, separator, test orders, refunds), and it lost nothing that mattered.
- **The difference is on `blog`.** The baseline never asked about the images, and never asked how the user would check the result. So its `/goal` doesn't preserve the images byte for byte, and doesn't include the user's own proof, a link checker with 0 broken links. It also wrote "Atom preferred" when the user wanted RSS. The skill caught all three: question 2 asks for *your* proof, and question 4 (ground truth) made the user correct Atom to RSS.
- **The skill's files are more checkable.** The skill arms wrote 13, 22 and 16 "Done when" criteria, every one with a proof command, and all three passed `check.sh`. The baselines wrote good evidence lists inside a single prompt, but not per goal. That is a difference in form, so it isn't scored.
- **The cost is real.** The skill took 8 user replies against 3: one for the 10 questions, one for the follow-up round, one for validation.

**Limits of this test**
- 3 repos, 1 run each, no variance.
- The simulated user is cooperative and literal. A real user would volunteer more, which helps the baseline, or answer less, which hurts both arms.
- The same author wrote the fixtures, the fact list and the regexes.
- The skill arm followed `SKILL.md` given in its prompt, with the scaffold already run. It was not invoked through the plugin system.
- The validation replies were standardized to "OK, and no to `settings.json`", so nothing was written outside `docs/`. The `blog` skill arm was scored at its validation step, since its files were already written. Its third reply is counted but was never sent.
- In the `blog` baseline, the first simulated-user reply was lost and the user was re-run on the same message.

## What's inside

| Component | Role |
|---|---|
| `skills/setup/SKILL.md` | `/goal-loop:setup <slug>`: the interview, the drafting and the validation round |
| `agents/goal-reviewer.md` | Read-only reviewer with a fresh context. Returns `REVIEW goal N: OK` or `KO` with evidence. |
| `hooks/hooks.json` | `PreCompact`, `SessionStart(compact)`, `SubagentStop` (receipt), `PreToolUse` and `PostToolUse` (review guard) |
| `scripts/check.sh` | Lint: sections, consistent N, every criterion has a proof, no `{{…}}` left, prompt ≤ 4,000 chars |
| `scripts/review_receipt.sh` | On a reviewer's `OK`, writes `.reviews/goal_N.ok`. Refuses if the reviewer's prompt dictated the verdict, or if the reviewer never opened `goal_N.md`. |
| `scripts/review_guard.sh` | Blocks writes into `.reviews/`, and resets an unbacked `Review: OK` to `pending` |
| `scripts/scaffold.sh`, `state.sh`, `precompact.sh`, `reinject.sh` | Folder creation, state reading, compaction support |
| `templates/` | `tasklist.md`, `goal_N.md`, `prompt_goal.md` |
| `bench/` | The benchmark: fixtures, scorer, fact sheets, raw outputs. Not loaded by the plugin. |

The current goal isn't stored anywhere. It's recomputed from `tasklist.md`: the first `## Goal k:` section whose `Review:` line doesn't say `OK`. With no active project, every hook exits silently.

## Limits, stated plainly

From the official documentation:
- The `/goal` evaluator only reads the conversation. Proofs and verdicts must be *shown* there.
- A `/goal` condition is limited to 4,000 characters, and `/clear` clears the goal.
- A skill can't start `/goal`. You paste it yourself, or run `claude -p "$(cat docs/goals/<slug>/prompt_goal.md)"`.
- A plugin can't ship a `settings.json`. If `"autoCompactEnabled": false` is set in `~/.claude/settings.json`, no compaction threshold applies.

The review guard makes cheating harder, but it is not a sandbox:
- Hooks fail open. If `bash` is missing or a script errors, nothing is blocked.
- The guard watches `Edit`, `Write`, `Bash` and `PowerShell`. A tool it doesn't match, such as an MCP filesystem server, can still write the file.
- The `.reviews` block is a substring match on the path or the command.
- If the reviewer's transcript isn't available, the receipt is written without the two anti-forgery checks.
- It is tested with 18 unit-test cases and with a replay of a real `SubagentStop` payload, including a real dictated-verdict case, which it correctly refused. It has not yet been observed in a full live `/goal` run.

The interview has costs and limits too:
- It costs round trips: 2 to 3 user replies in the benchmark, against 1 for a plain prompt.
- It can only surface what the coverage list or the repo points to. A constraint you never mention and the repo never shows stays invisible.

## Windows

The scripts are plain `bash`, `grep`, `sed` and `awk`, and run under Git for Windows' Bash. From Git Bash, an argument starting with `/` may be rewritten as a path: `/compact` becomes `C:/Program Files/Git/compact`. To avoid this, prefix `claude -p "/…"` with `MSYS_NO_PATHCONV=1`.

## Tests

```bash
bash tests/test_check.sh   # 13 cases: check.sh lint
bash tests/test_hooks.sh   # 11 cases: compaction hooks, simulated JSON input
bash tests/test_guard.sh   # 18 cases: review receipt and guard
```

End-to-end run (December 2026, earlier version, a small Python project with N = 2):
- the setup reached `CHECK OK`;
- the reviewer, run before any work, returned KO with 9 gaps and changed no file;
- the native `/goal` loop produced 2 OK reviews, 2 commits and 20 green tests;
- a real auto-compaction (120k → 28k tokens) kept the `PreCompact` instructions, and the current goal was re-injected and identified without any tool call.

## License

MIT
