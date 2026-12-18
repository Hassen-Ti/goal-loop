/goal
GOAL: Complete goals 1 to 3 of docs/goals/blog/tasklist.md, in order, up to the Astro blog on branch astro: `npm run build` passes, outputs dist/ with the same URLs as the Jekyll blog and /feed.xml, and linkinator reports 0 broken links.
METHOD: for each goal N: read docs/goals/blog/goal_N.md and the shared rules in tasklist.md; do the goal; tick its tasks in tasklist.md; launch the goal-reviewer subagent (instructions in tasklist.md) and show its verdict; if the review passes, make a local commit for the goal on branch astro (never push, never merge). Never move on to the next goal unless the review passes.
DONE WHEN: all 3 goals are ticked in tasklist.md, each with a passed review shown and a commit, and the final `npm run build` output, the `npx linkinator ./dist --recurse` output (0 broken links) and the list of built URLs are shown in the conversation.
IF BLOCKED: stop, write the blocker in tasklist.md (exact cause, what is done, what you need from me) and report it. Never bypass a shared rule.
LIMIT: at most 80 iterations of your work loop per goal (one iteration = one response with its tool calls); beyond that, stop with a progress report.
