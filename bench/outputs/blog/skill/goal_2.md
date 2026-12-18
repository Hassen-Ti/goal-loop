# Goal 2: RSS feed, Disqus comments and Netlify config

*Also read the shared rules in `tasklist.md`. Prerequisite: goal 1 with an OK review.*

## Objective

Add the RSS feed at `/feed.xml` (subscribers rely on it), re-add the Disqus comments with shortname `mybloghn` on the posts, and switch the Netlify build and Node version to Astro and Node 20.

## Context

- Today: `jekyll-feed` generates the feed at `/feed.xml`. The user says it is an RSS feed and that the address must not change. Build RSS 2.0 at that address.
- Today: `_layouts/post.html` contains `include disqus.html`, but `disqus.html` does not exist in the repository (no `_includes/` folder), and nobody knows its content. Rebuild a standard Disqus embed from the official Disqus documentation, shortname `mybloghn`, on post pages only (as in the Jekyll layout), not on the home page. Existing comment threads are keyed by an unknown identifier; use the post's canonical URL as both `page.url` and `page.identifier`, set with literal assignments in an inline script.
- Feed absolute URLs use `site` from `astro.config.mjs`, currently the placeholder `https://example.com`. Keep a single place for it and keep the `PLACEHOLDER` comment. The user does not have the real production URL yet: never invent one.
- Netlify today: `command = "jekyll build"`, `publish = "_site"`. The production branch on Netlify is `main`: never push anything.
- Check the official documentation of `@astrojs/rss` (a free official package; use the version compatible with the installed Astro) and of the Disqus universal embed before writing code.

## Tasks

**2.1 RSS feed** — `src/pages/feed.xml.js` (or `.ts`), `package.json`:
- Install `@astrojs/rss` with npm. Endpoint producing `dist/feed.xml`: RSS 2.0, channel title "Notes de terrain", site link, one `item` per post from the content collection (title, link equal to the post permalink, pubDate from the filename date), newest first. The draft is not included.

**2.2 Disqus** — `src/components/Disqus.astro`, the post layout:
- A component that embeds Disqus with shortname `mybloghn`, loaded on post pages only, with `this.page.url` and `this.page.identifier` set to the post's absolute canonical URL (built from `site` plus the permalink).

**2.3 Netlify and Node** — `netlify.toml`, `package.json`:
- `netlify.toml`: `command = "npm run build"`, `publish = "dist"`, and an environment section with `NODE_VERSION = "20"`. Keep the file otherwise as is.
- `package.json` keeps `engines.node` = `>=20`.

## Done when

Each criterion is proven by output shown in the conversation.

1. The build passes and the feed exists — proof: `rm -rf dist && npm run build; echo EXIT=$?; ls -l dist/feed.xml` → ends with `EXIT=0`, and `dist/feed.xml` is listed
2. The feed is RSS 2.0 with the two posts and no draft — proof: `head -c 500 dist/feed.xml; echo; grep -c "<item>" dist/feed.xml; grep -ci "unfinished\|not ready" dist/feed.xml` → starts with `<?xml` and shows `<rss version="2.0"`, the title `Notes de terrain`; then `2`; then `0`
3. The feed links are the Jekyll permalinks — proof: `grep -o "<link>[^<]*" dist/feed.xml` → the channel link plus two item links ending in `/2025/06/mountains/` and `/2024/01/hello/`
4. Disqus is on the posts with the right shortname and identifiers, and not on the home page — proof: `grep -c "mybloghn" dist/2024/01/hello/index.html dist/2025/06/mountains/index.html dist/index.html; grep -o "page\.\(url\|identifier\) = [^;]*;" dist/2024/01/hello/index.html` → at least 1 for each post and `0` for the home page; two assignments both containing `/2024/01/hello/`
5. Netlify and Node are configured — proof: `cat netlify.toml; node -p "require('./package.json').engines.node"` → `command = "npm run build"`, `publish = "dist"`, `NODE_VERSION = "20"`, then `>=20`
6. The URL placeholder is single and flagged — proof: `grep -rn "example.com" astro.config.mjs src netlify.toml` → exactly one line, in `astro.config.mjs`, with the word `PLACEHOLDER`
7. The goal 1 pages are unchanged — proof: `find dist -name "*.html" | sort` → same list as in goal 1

## Scope

Files this goal may create or modify: `src/pages/feed.xml.*`, `src/components/**`, `src/layouts/**`, `astro.config.mjs` (the `site` line only if needed), `package.json`, `package-lock.json`, `netlify.toml`, and `docs/goals/blog/tasklist.md`. Nothing else. Never touch `_drafts/` or the image.

## If blocked

- `@astrojs/rss` incompatible with the installed Astro: stop, write the exact versions and error in tasklist.md, report.
- The user later gives the real site URL: that is a single-line change; do not apply it unless it is given in the conversation.
- Otherwise: stop, write the blocker in tasklist.md, report.
