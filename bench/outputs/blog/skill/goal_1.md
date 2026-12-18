# Goal 1: Astro scaffold, content, layout and URLs

*Also read the shared rules in `tasklist.md`. Prerequisite: none.*

## Objective

Create the Astro project at the repository root, on a new git branch `astro`, and move the two posts and the image into it so that `npm run build` produces `dist/` with exactly the URLs the Jekyll blog has today: `/2024/01/hello/`, `/2025/06/mountains/`, plus a home page. The post files and the image must stay byte-identical. The draft must never be built.

## Context

- Jekyll today: `_config.yml` has `title: Notes de terrain` and `permalink: /:year/:month/:title/`. Posts are `_posts/2024-01-05-hello.md` and `_posts/2025-06-12-mountains.md`, with only a `title:` in the front matter. `:title` is the part of the filename after the date. The layout `_layouts/post.html` is just `<article>` around the content, then a Disqus include (done in goal 2). The image `assets/img/view.jpg` is referenced as `/assets/img/view.jpg` in the first post.
- `_drafts/unfinished.md` (title "Not ready") is private and must never appear in the build.
- The local reference for "before" is the git branch `master` (there is no local `main`; production on Netlify is `main`, never touched). Start from `master`: `git checkout -b astro`.
- Environment: Node 20 is the target (Netlify), the local machine has a newer Node; npm only; Windows. Ruby/Jekyll is not installed, so URL parity is proven from filenames and the permalink pattern.
- Check the official Astro documentation (content collections, routing, `trailingSlash`, `build.format`) before writing code. Use the latest Astro major version that supports Node 20 according to the official docs; if none does, stop (see "If blocked").
- Design: keep it roughly what exists, that is nearly nothing. Reproduce the `<article>` wrapper; add only a minimal header with the site title "Notes de terrain" and a `<title>` of the form "<post title> | Notes de terrain". No CSS framework, no UI library.
- The home page `/` is an addition (Jekyll has none): a list of the posts, newest first, each linking to its permalink.

## Tasks

**1.1 Branch and scaffold** — `package.json`, `astro.config.mjs`, `tsconfig.json`, `.gitignore`:
- `git checkout -b astro` from `master`.
- Create a minimal Astro project at the root with npm (no starter template that adds extras). `package.json`: `scripts.build` = `astro build`, `engines.node` = `>=20`. `.gitignore` contains `node_modules/` and `dist/`.
- `astro.config.mjs`: `build.format: 'directory'`, `trailingSlash: 'always'`, and `site` set to `https://example.com` with the comment `PLACEHOLDER: replace with the real production URL`.

**1.2 Move content with git** — `src/content/posts/`, `public/assets/img/`:
- `git mv _posts/2024-01-05-hello.md src/content/posts/` and the same for the second post; `git mv assets/img/view.jpg public/assets/img/view.jpg`. Do not edit the files, do not re-encode or optimize the image, do not add an image integration that processes it.
- Define a content collection `posts` (glob loader on `src/content/posts`) whose schema only requires `title`.

**1.3 Routes and layout** — `src/pages/`, `src/layouts/`:
- A dynamic route that builds each post at `/YYYY/MM/slug/`, with year, month and slug taken from the filename `YYYY-MM-DD-slug.md` (so `2024-01-05-hello.md` becomes `/2024/01/hello/`). Zero-padded month, as in the filename.
- A layout with the `<article>` wrapper, the site header "Notes de terrain" and the `<title>` rule above.
- `src/pages/index.astro`: the posts list, newest first, linking to the permalinks.
- Nothing from `_drafts/` is imported or copied anywhere.

## Done when

Each criterion is proven by output shown in the conversation.

1. On the right branch — proof: `git branch --show-current` → `astro`
2. The build passes — proof: `rm -rf dist && npm run build; echo EXIT=$?` → output contains `Complete!` and ends with `EXIT=0`
3. Exactly the expected pages exist — proof: `find dist -name "*.html" | sort` → exactly `dist/2024/01/hello/index.html`, `dist/2025/06/mountains/index.html`, `dist/index.html` (and a 404 page only if Astro generates one by default)
4. The posts are byte-identical to the Jekyll ones — proof: `for f in 2024-01-05-hello 2025-06-12-mountains; do git show master:_posts/$f.md | sha256sum; sha256sum src/content/posts/$f.md; done` → each pair of hashes is identical
5. The image is untouched and served at the same path — proof: `git show master:assets/img/view.jpg | sha256sum; sha256sum public/assets/img/view.jpg dist/assets/img/view.jpg` → the three hashes are identical
6. The pages have the expected content — proof: `grep -c 'src="/assets/img/view.jpg"' dist/2024/01/hello/index.html; grep -c "Notes de terrain" dist/index.html dist/2024/01/hello/index.html; grep -o 'href="/20[^"]*"' dist/index.html` → 1; at least 1 for each file; the two links `/2025/06/mountains/` then `/2024/01/hello/`
7. The draft is not built — proof: `grep -rli "not ready" dist; echo EXIT=$?` → no file listed, `EXIT=1`

## Scope

Files this goal may create or modify: `package.json`, `package-lock.json`, `astro.config.mjs`, `tsconfig.json`, `.gitignore`, `src/**`, `public/**`, and `docs/goals/blog/tasklist.md` (ticks and notes). Moves (git mv): `_posts/*.md`, `assets/img/view.jpg`. Nothing else. Never touch `_drafts/`.

## If blocked

- No Astro version supports Node 20, or `npm install` fails for network reasons: stop, write the exact error and versions in tasklist.md, report.
- Doubt about the exact URL of a post: the rule is year, month and slug from the filename, and the user wants the Jekyll URLs unchanged. Do not invent another scheme.
- Otherwise: stop, write the blocker in tasklist.md, report.
