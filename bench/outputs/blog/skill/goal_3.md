# Goal 3: Remove Jekyll, check links, final proofs

*Also read the shared rules in `tasklist.md`. Prerequisite: goal 2 with an OK review.*

## Objective

Delete the remaining Jekyll files on the branch `astro`, update the README, and prove the whole migration: clean build, 0 broken links on the built site, same URLs, feed present, image untouched, draft not published.

## Context

- Deleting the Jekyll files on the branch is approved by the user. After goal 1, `_posts/` and `assets/` were already moved. Remaining Jekyll files: `Gemfile` (and `Gemfile.lock` if it exists), `_config.yml`, `_layouts/`. The `README.md` says "built with Jekyll" and must describe Astro instead.
- `_drafts/unfinished.md` is NOT deleted (it is the user's private note): keep it exactly as it is, outside of the build. Deleting it is the user's decision.
- The link checker is `linkinator` run through `npx` (free, no account). Proof is its own output.
- The user merges `astro` into `main` himself: never merge, never push.

## Tasks

**3.1 Delete Jekyll files** — repository root:
- `git rm` `Gemfile`, `Gemfile.lock` (if tracked), `_config.yml`, and `_layouts/post.html`. Leave `_drafts/` alone.

**3.2 README** — `README.md`:
- Short text: personal blog built with Astro; `npm install`, `npm run dev` to preview, `npm run build` to build into `dist/`; Node 20 or later. No mention of Jekyll.

**3.3 Final verification** — no file change:
- Run every command of "Done when" on a clean build and show the raw outputs.
- Copy into `tasklist.md` ("Blockers and notes") the open points for the user: the placeholder `site` URL to replace before merging, and the Disqus identifier remark (the old identifier is unknown, existing comment threads may not reappear).

## Done when

Each criterion is proven by output shown in the conversation.

1. Jekyll files are gone and the draft is kept — proof: `git ls-files Gemfile Gemfile.lock _config.yml _layouts _posts assets; ls _drafts; git diff master --stat -- _drafts` → first command prints nothing; `unfinished.md` is listed; the diff is empty
2. Clean build — proof: `rm -rf dist && npm run build; echo EXIT=$?` → contains `Complete!`, ends with `EXIT=0`
3. 0 broken links — proof: `npx linkinator ./dist --recurse; echo EXIT=$?` → a line `Successfully scanned` with no broken link listed, and `EXIT=0`
4. Final URLs and feed — proof: `find dist -name "*.html" | sort; ls -l dist/feed.xml` → `dist/2024/01/hello/index.html`, `dist/2025/06/mountains/index.html`, `dist/index.html` (plus a default 404 page if any), and `dist/feed.xml` present
5. Image not re-encoded — proof: `git show master:assets/img/view.jpg | sha256sum; sha256sum public/assets/img/view.jpg dist/assets/img/view.jpg` → the three hashes are identical
6. Draft not published — proof: `grep -rli "not ready\|unfinished" dist; echo EXIT=$?` → no file listed, `EXIT=1`
7. README migrated — proof: `grep -c "npm run build" README.md; grep -ci jekyll README.md` → at least `1`, then `0`
8. Branch and history — proof: `git branch --show-current; git log --oneline master..astro` → `astro`, and commits `goal 2:` and `goal 1:` (the commit for goal 3 is made after the review)

## Scope

Files this goal may delete: `Gemfile`, `Gemfile.lock`, `_config.yml`, `_layouts/post.html`. May modify: `README.md`, `docs/goals/blog/tasklist.md`. Nothing else. Never touch `_drafts/`, `public/assets/`, or the posts.

## If blocked

- `npx linkinator` cannot be downloaded (no network): stop, write the exact error in tasklist.md, report. Do not replace it by a handmade checker.
- Broken links reported: fix the cause in the source if it is in scope; if it needs a file outside the scope, stop and report.
- Otherwise: stop, write the blocker in tasklist.md, report.
