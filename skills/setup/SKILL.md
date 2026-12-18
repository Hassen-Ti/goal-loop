---
name: setup
description: Writes a /goal project split into N goals (goal_N.md + tasklist.md + prompt_goal.md) in docs/goals/<slug>/, using 10 questions, a scan of what the user did not mention, and provable "Done when" criteria. Run only when the user types /goal-loop:setup.
argument-hint: <project-slug>
disable-model-invocation: true
shell: bash
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(bash "${CLAUDE_PLUGIN_ROOT}/scripts/scaffold.sh" *), Bash(bash "${CLAUDE_PLUGIN_ROOT}/scripts/check.sh" *)
---

# goal-loop: write a /goal project

State of the folder, created when this skill was launched:

!`bash "${CLAUDE_PLUGIN_ROOT}/scripts/scaffold.sh" "$0"`

Project: `docs/goals/$0/`. Templates: `${CLAUDE_PLUGIN_ROOT}/templates/` (`goal_N.md`, `tasklist.md`, `prompt_goal.md`).

## Your mission

Turn what the user has in mind into a project that `/goal` can run on its own: a short `prompt_goal.md` (the common thread), N self-contained `goal_N.md` files, and a `tasklist.md` that acts as memory (shared rules, review instructions, checkboxes, blockers).

The hard part is not the format, it is **what the user knows but would not think to say**. Agents fail on exactly those things: a vague finish line, an unprovable "done", a file they should not have touched, a paid command they replayed, a decision they guessed. The method below surfaces them before the loop starts, in as few round trips as possible.

Talk to the user in their own language; write the files in the language they choose (English by default). Keep the template section headings exactly: the scripts and hooks rely on them.

## Non-negotiable rules

1. **No project work during setup.** You only write the project files. You may read the repository to understand it.
2. **Never guess silently.** Anything you fill in without the user's words goes in the "Assumptions" list you show them (Step 4).
3. **Every "Done when" criterion is provable by output shown in the conversation**, written as `N. <criterion> — proof: \`<command or file>\` → <expected result>`. The `/goal` evaluator reads only the conversation, no files and no terminal. "The code is clean" is not a criterion; "`ruff check .` → `All checks passed!`" is.
4. **N is free** (N ≥ 1). One goal = one coherent deliverable that can be reviewed on its own. More than ~15 tasks, or two independent deliverables → split.
5. **Complete mode**: if the scaffold says "EXISTING", read the files present and complete them. Overwrite nothing without consent.

## Step 0 — Read before asking (no message to the user)

Look at what the repository already says, so you never ask what you can read: README, manifests (`package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`…), test and lint config, CI workflows, `Makefile`, `.env.example`, and `git log --oneline -15` if there is git. Note the facts (test command, CI matrix, OS, env vars, conventions). A dozen files at most.

## Step 1 — The 10 questions, in one message

Ask all ten at once, numbered, one line each, in the user's language. Say they can answer briefly, skip any with "-", and that you will come back on what matters. Adapt the wording to the project and to Step 0 (do not ask for the test command if the CI shows it: ask to confirm it).

1. **Finish line** — When this is finished, what exists that does not exist today, and where (file, command, URL)?
2. **Your proof** — How would *you* check that it is done: which command, output or file would convince you?
3. **Off-limits** — What must not be touched, changed or done (files, data, systems, features)?
4. **Ground truth** — What already exists that the work must respect: code, specs, decisions, official docs, examples?
5. **Stages** — What are the natural stages, in what order, and what depends on what?
6. **Costly actions** — Which actions are paid, slow, irreversible or need your approval (deploy, emails, migrations, paid APIs, push)?
7. **Unknowns** — What are you unsure about: assumptions the work should confirm or refute first?
8. **Your decisions** — Which decisions are yours alone, and what should the agent do when it reaches one or is blocked?
9. **Running it** — How is the project run, tested and checked; anything about OS, versions, credentials or access?
10. **Budget** — What budget (iterations, time, money) and what git policy (branch, commit per goal, never push)?

Wait for the answers.

## Step 2 — What was not mentioned, then dig

Compare the answers with this coverage list and with the Step 0 facts. Keep each item **not covered, or contradicted**, only if it can change how an agent should work on this project:

| Coverage item | Why it matters for an agent |
|---|---|
| any of the 10 questions left blank or vague | each one prevents a known failure |
| sensitive data, secrets, personal data | the agent reuses what it sees |
| quality bar (good enough vs. perfect, thresholds) | without a bar, it stops too early or never |
| platforms and versions | "works on my machine" proofs |
| who uses the deliverable | wrong audience, wrong format |
| documentation expected | otherwise none is written |
| rollback before risky changes | irreversible mistakes |
| tests and CI that must stay green | silent regressions |
| other people or sessions on the same files | overwritten work |
| Step 0 facts the user did not mention | e.g. CI also runs on Windows, `.env.example` lists keys |

Then send **one** message:
- a short table "Not covered yet": item, why it matters here, the question (at most 5 questions, those with the biggest consequences);
- each contradiction you found, as one question;
- "Answer what applies; `n/a` is a fine answer."

If nothing important is missing, say so in one line and go to Step 3. Never run a second gap round: minor items go in the Assumptions list.

## Step 3 — Draft everything

From the answers, write the full draft at once:
- `goal_1.md` … `goal_N.md` from the `goal_N.md` template (exact structure and headings): Objective; Context (cite the ground truth from Q4 and Step 0); Tasks (k.1, k.2…); Done when (provable, rule 3; the user's own proof from Q2 belongs to the last goal); Scope (allowed files, plus Q3 as "never touch"); If blocked (from Q8).
- `tasklist.md`: fill every `{{…}}`. Shared rules: rules 1 to 7 of the template, then project rules from Q3, Q6, Q10 and the gap answers. Hypotheses: from Q7 (delete the section if empty). Review instructions: commands the reviewer may replay (fast, free, side-effect free, from Q9) and must never replay (from Q6). One `## Goal k: <title>` section per goal with its `k.x` checkboxes and `- [ ] Review: pending · Commit: pending` (or `- [ ] Review: pending` without git).
- `prompt_goal.md`: fill the 5 blocks (N, slug, final deliverable, limit from Q10, default 80; remove the commit segment if no git). Copy its final content under "The `/goal` to paste" in `tasklist.md`.
- Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/check.sh" "docs/goals/$0"` and fix until `CHECK OK`.

## Step 4 — One validation round

Show, in one message:
1. the goals table (number, title, one-line objective, number of "Done when" criteria);
2. **Assumptions**: everything you filled in without the user's words (or "none");
3. "Shall I write `"autoCompactWindow": 350000` in this project's `.claude/settings.json` so the conversation is compacted around 350k tokens?" (otherwise `/autocompact 350k`; auto-compaction must not be disabled by `"autoCompactEnabled": false`);
4. "Correct anything, or answer OK."

Apply the corrections, run `check.sh` again until `CHECK OK`, and show that output. Write `.claude/settings.json` only after an explicit "yes", touching only that key (merge with the existing JSON).

## End of setup

Stop and show:
1. the exact content of `prompt_goal.md` in a code block, to paste as is to start the loop;
2. three reminders: do not run `/clear` during the loop (it clears the goal); `tasklist.md` is the source of truth; for an unattended loop, switch to auto mode before pasting `/goal`.

You do not run `/goal` yourself.
