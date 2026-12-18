# Task list — Migrate the blog from Jekyll to Astro

*Project `blog`. Kept up to date at the end of each goal by the agent running the /goal loop.*

**Purpose**: migrate the personal blog "Notes de terrain" (2 posts, 1 image, Netlify) from Jekyll to Astro, on the git branch `astro`, for the blog owner, his readers and his RSS subscribers. Every existing URL (`/:year/:month/:title/`) and the RSS feed at `/feed.xml` stay the same, Disqus (shortname `mybloghn`) is kept, the design stays roughly the same. Out of scope: publishing the draft, optimizing images, new features, deploying, merging, any push.

## The `/goal` to paste

Exact content of `docs/goals/blog/prompt_goal.md`.

```
/goal
GOAL: Complete goals 1 to 3 of docs/goals/blog/tasklist.md, in order, up to the Astro blog on branch astro: `npm run build` passes, outputs dist/ with the same URLs as the Jekyll blog and /feed.xml, and linkinator reports 0 broken links.
METHOD: for each goal N: read docs/goals/blog/goal_N.md and the shared rules in tasklist.md; do the goal; tick its tasks in tasklist.md; launch the goal-reviewer subagent (instructions in tasklist.md) and show its verdict; if the review passes, make a local commit for the goal on branch astro (never push, never merge). Never move on to the next goal unless the review passes.
DONE WHEN: all 3 goals are ticked in tasklist.md, each with a passed review shown and a commit, and the final `npm run build` output, the `npx linkinator ./dist --recurse` output (0 broken links) and the list of built URLs are shown in the conversation.
IF BLOCKED: stop, write the blocker in tasklist.md (exact cause, what is done, what you need from me) and report it. Never bypass a shared rule.
LIMIT: at most 80 iterations of your work loop per goal (one iteration = one response with its tool calls); beyond that, stop with a progress report.
```

---

## Shared rules (apply to every goal)

1. **Proof**: every "Done when" criterion is proven by the **raw output** of a command or by a file's content, **shown in the conversation**. The /goal evaluator only reads the conversation.
2. **Review**: at the end of each goal, launch the `goal-reviewer` subagent with only the goal number and this project folder, and **show its verdict** in the conversation. No OK review, no next goal. A goal-loop hook keeps "Review: OK" tied to a real verdict: written without one, it is set back to pending.
3. **Commits**: one local commit per goal after an OK review, on branch `astro`, message `goal N: <title>`, only the files in scope. Never commit on `main` or `master`.
4. **Secrets**: no secrets in the code or in these files.
5. **Official documentation**: every library, API or tool is checked against its official documentation before writing code.
6. **Scope**: a goal only modifies the files listed in its "Scope" section.
7. **Blockers**: when blocked, stop, write it under "Blockers and notes" (exact cause, what is done, what the user must do) and report it. Never bypass a shared rule.
8. **Never push, never merge**: Netlify deploys `main` on every push, so no `git push` of any branch and no merge into `main` or `master`. The user merges `astro` himself. The local base branch for comparisons is `master` (there is no local `main`).
9. **Draft**: `_drafts/unfinished.md` is never built, copied, published or deleted.
10. **Images**: `assets/img/view.jpg` is only moved (`git mv`) to `public/assets/img/`; never re-encoded, resized or optimized. Posts stay byte-identical.
11. **URLs and feed**: post URLs stay `/YYYY/MM/slug/` and the feed stays `/feed.xml` as RSS. Never change them.
12. **Costs and installs**: no paid service, no account. Only npm packages needed by Astro, `@astrojs/rss` and, via `npx`, `linkinator`. Node 20 compatibility is required (`engines.node` = `>=20`, `NODE_VERSION = "20"`). Package manager: npm.
13. **Site URL**: the real production URL is unknown; the `site` value stays the single flagged placeholder `https://example.com`. Never invent a URL.
14. **Decisions**: when a decision is needed and not covered here, pick the simplest option and note it under "Blockers and notes".

## Hypotheses

| # | Hypothesis |
|---|---|
| H1 | The latest Astro major version supports Node 20 (check the official docs; otherwise stop). |
| H2 | With `build.format: 'directory'` and `trailingSlash: 'always'`, the URLs match the Jekyll ones exactly, and Netlify serves them. |
| H3 | An RSS 2.0 feed at `/feed.xml` is what subscribers expect (the Jekyll feed's item identifiers are unknown, so readers may see old posts as new). |
| H4 | Existing Disqus threads are keyed by the page URL; the old `disqus.html` is missing, so they may not reappear with the new identifiers. |

## Review subagent instructions

Run at the end of each goal with the `goal-reviewer` subagent, giving it the goal number and this project (`docs/goals/blog/`).

Commands the reviewer **may** replay (free and side-effect free): reading files, `git status`, `git diff`, `git log`, `git show master:<path>`, `git branch --show-current`, `ls`, `find`, `grep`, `sha256sum`, `node -p`, `rm -rf dist && npm run build` (local, free), and, for goal 3, `npx linkinator ./dist --recurse`.
Commands it **never** replays (paid, slow or with side effects): `git push`, `git merge`, any Netlify or deploy command, `npm install` or `npx` of anything other than `linkinator`, any command that touches `_drafts/` or the image — for those, it checks the files produced and the output shown in the conversation.

Expected verdict: `REVIEW goal N: OK` or `REVIEW goal N: KO` with the list of gaps, each with its proof.
KO → fix, then review again. After 2 KO reviews on the same goal: stop and report.

---

<!-- One section per goal, from 1 to N, in this exact format (the compaction hooks read the "Review:" line). -->

## Goal 1: Astro scaffold, content, layout and URLs

To do goal 1, read `goal_1.md`. When done, update this task list and launch the review subagent.

- [ ] 1.1 Create branch `astro` and the Astro scaffold (package.json with engines, config, .gitignore)
- [ ] 1.2 `git mv` the posts and the image; define the `posts` collection
- [ ] 1.3 Dynamic route `/YYYY/MM/slug/`, layout, home page
- [ ] Review: pending · Commit: pending

---

## Goal 2: RSS feed, Disqus comments and Netlify config

To do goal 2, read `goal_2.md`. When done, update this task list and launch the review subagent.

- [ ] 2.1 RSS 2.0 feed at `/feed.xml`
- [ ] 2.2 Disqus component (shortname `mybloghn`) on posts only
- [ ] 2.3 `netlify.toml` (npm run build, dist, NODE_VERSION 20)
- [ ] Review: pending · Commit: pending

---

## Goal 3: Remove Jekyll, check links, final proofs

To do goal 3, read `goal_3.md`. When done, update this task list and launch the review subagent.

- [ ] 3.1 Delete the Jekyll files (keep `_drafts/`)
- [ ] 3.2 Rewrite the README for Astro
- [ ] 3.3 Final verification (build, linkinator, URLs, feed, image hash, draft) and open points noted
- [ ] Review: pending · Commit: pending

---

## Blockers and notes

- None so far.
