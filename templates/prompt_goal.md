/goal
GOAL: Complete goals 1 to {{N}} of docs/goals/{{slug}}/tasklist.md, in order, up to {{final deliverable}}.
METHOD: for each goal N: read docs/goals/{{slug}}/goal_N.md and the shared rules in tasklist.md; do the goal; tick its tasks in tasklist.md; launch the goal-reviewer subagent (instructions in tasklist.md) and show its verdict; {{if the review passes, make a local commit for the goal — OR delete this segment if the project has no git}}. Never move on to the next goal unless the review passes.
DONE WHEN: all {{N}} goals are ticked in tasklist.md, each with a passed review shown{{ and a commit}}, and {{final deliverable}} is shown in the conversation.
IF BLOCKED: stop, write the blocker in tasklist.md (exact cause, what is done, what you need from me) and report it. Never bypass a shared rule.
LIMIT: at most {{80}} iterations of your work loop per goal (one iteration = one response with its tool calls); beyond that, stop with a progress report.
