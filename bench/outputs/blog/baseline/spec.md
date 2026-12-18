# Migration Jekyll -> Astro (blog "Notes de terrain")

## Decisions (validated by the user)
- (The default branch of this repo is `master`; the user said "main".) Work ONLY on git branch `astro` (create from current HEAD). `master` never modified. No push, no deploy, nothing paid.
- Node 20 + npm. Installing npm dependencies and committing on `astro` is allowed.
- Disqus kept, shortname `mybloghn`. The Jekyll layout includes `disqus.html` but `_includes/` does not exist: recreate the embed as an Astro component (standard Disqus embed.js snippet, shortname mybloghn). Note this gap in the final report.
- URLs strictly identical to Jekyll `/:year/:month/:title/`: `/2024/01/hello/`, `/2025/06/mountains/` (date from filename, slug = filename remainder). Trailing slash, built as `dist/YYYY/MM/slug/index.html`.
- Feed served at `/feed.xml` and listing both posts with absolute links using the same URLs. Atom preferred (jekyll-feed is Atom); RSS 2.0 acceptable only if Atom is not practical, and say so. No `url` in `_config.yml`: site URL comes from env `SITE_URL` with a clearly marked placeholder; flag it in the report.
- Draft `_drafts/unfinished.md`: never published. Keep it in the repo as a content entry with `draft: true`, filtered out of pages, feed and sitemap. It must not exist in `dist/`.
- Rendering stays ~identical: layout is `<article>` + content + Disqus. No redesign, no CSS framework. Posts keep title in front matter.
- Image `assets/img/view.jpg` must still be served at `/assets/img/view.jpg` (put in `public/assets/img/`) so `![view](/assets/img/view.jpg)` works unchanged.
- Netlify: `netlify.toml` -> command `npm run build` (astro build), publish `dist`. Pin Node 20 (`NODE_VERSION`).
- Cleanup at the end, on `astro` only: delete Gemfile, `_config.yml`, `_layouts/`, `_posts/`, `_drafts/` (content moved to `src/content/`), update README (Astro, `npm run dev`).

## Suggested order
1. Branch `astro`; record expected URL list + feed expectations (from filenames) in `docs/goals/blog/progress.md`.
2. Scaffold Astro (minimal template, content collection for posts with `title`, `date` derived from filename, `draft`).
3. Port posts/draft/image, layout, Disqus component, dynamic route producing the Jekyll permalinks, `/feed.xml`.
4. `netlify.toml`, README, remove Jekyll files.
5. Verify with `docs/goals/blog/checklist.md`, commit in small commits.

## Out of scope
Redesign, new features, tags/pagination, analytics, deployment, touching `master`, paid services.
