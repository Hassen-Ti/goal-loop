# Task list — {{project title}}

*Project `{{slug}}`. Kept up to date at the end of each goal by the agent running the /goal loop.*

**Purpose**: {{one paragraph: what the project must produce, for whom, and what is out of scope}}

## The `/goal` to paste

Exact content of `docs/goals/{{slug}}/prompt_goal.md`.

---

## Shared rules (apply to every goal)

1. **Proof**: every "Done when" criterion is proven by the **raw output** of a command or by a file's content, **shown in the conversation**. The /goal evaluator only reads the conversation.
2. **Review**: at the end of each goal, launch the `goal-reviewer` subagent with only the goal number and this project folder, and **show its verdict** in the conversation. No OK review, no next goal. A goal-loop hook keeps "Review: OK" tied to a real verdict: written without one, it is set back to pending.
3. **Commits**: {{one local commit per goal after an OK review, message `goal N: <title>`, only the files in scope; never push, never commit on main — OR "project without git: no commits"}}
4. **Secrets**: no secrets in the code or in these files.
5. **Official documentation**: every library, API or tool is checked against its official documentation before writing code.
6. **Scope**: a goal only modifies the files listed in its "Scope" section.
7. **Blockers**: when blocked, stop, write it under "Blockers and notes" (exact cause, what is done, what the user must do) and report it. Never bypass a shared rule.
{{8. … project-specific rules (branch, budget, forbidden data, commands never to run…)}}

## Hypotheses (optional)

{{Delete this section if the project has no hypotheses to confirm or refute.}}

| # | Hypothesis |
|---|---|
| H1 | {{…}} |

## Review subagent instructions

Run at the end of each goal with the `goal-reviewer` subagent, giving it the goal number and this project (`docs/goals/{{slug}}/`).

Commands the reviewer **may** replay (free and side-effect free): {{e.g. fast tests, linter, reading files, git status, git diff}}.
Commands it **never** replays (paid, slow or with side effects): {{e.g. deploys, sending emails, paid API calls, migrations}} — for those, it checks the files produced and the output shown in the conversation.

Expected verdict: `REVIEW goal N: OK` or `REVIEW goal N: KO` with the list of gaps, each with its proof.
KO → fix, then review again. After 2 KO reviews on the same goal: stop and report.

---

<!-- One section per goal, from 1 to N, in this exact format (the compaction hooks read the "Review:" line). -->

## Goal 1: {{title}}

To do goal 1, read `goal_1.md`. When done, update this task list and launch the review subagent.

- [ ] 1.1 {{task}}
- [ ] Review: pending · Commit: pending

---

## Blockers and notes

- None so far.
