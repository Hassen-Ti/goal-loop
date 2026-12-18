# Usage
In the target repo run `/goal` followed by the text between the lines below (copy ONLY that text, 3000 chars max). Read spec.md first: the goal refers to it. `/clear` removes the goal.

---
Migrate this Jekyll blog to Astro, following docs/goals/blog/spec.md (read it first, it holds all decisions) and verifying with docs/goals/blog/checklist.md. Work only on git branch `astro`; never modify master (the repo's default branch, the one you called main), never push, never deploy, nothing paid; Node 20 + npm; commit often on `astro`.

Required end state: (1) `npm run build` succeeds. (2) dist has /2024/01/hello/index.html and /2025/06/mountains/index.html (same URLs as Jekyll /:year/:month/:title/), /feed.xml listing both posts with those URLs, and /assets/img/view.jpg. (3) Disqus embed with shortname mybloghn rendered on posts. (4) _drafts/unfinished.md is never published (draft:true, absent from dist, feed and sitemap). (5) rendering stays minimal like the old layout (article + content + Disqus), no redesign. (6) netlify.toml uses the Astro build and publishes dist. (7) Jekyll files (Gemfile, _config.yml, _layouts, _posts, _drafts) are removed from the branch, README updated, git status clean.

Proof rule: you may only consider this done after, in the SAME final turn, you have run the checklist commands and their raw output is visible in the conversation: branch name, npm run build exit 0, the dist file list, the URLS_OK / IMG_OK / DRAFT_ABSENT markers, the grep counts for mybloghn and both feed URLs, the netlify.toml contents, and the ls showing the Jekyll files gone. Do not claim success from memory of earlier turns; re-run. Then print a final report with the lines `GOAL_STATUS: DONE`, the commit list (git log --oneline master..astro), and any open points (notably: site URL placeholder via SITE_URL, Disqus include that was missing in the Jekyll repo, Atom vs RSS).

Stop conditions: if blocked by something needing the user (missing credential, a decision not in spec.md), print `GOAL_STATUS: BLOCKED` with the exact question and stop working. If you have used about 60 turns without reaching the end state, print `GOAL_STATUS: STUCK` with what remains and why.
---
