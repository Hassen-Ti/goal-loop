# Verification (run and PRINT the output in the conversation)
```
git branch --show-current                    # astro
git diff --stat master..astro -- . | tail -1   # (master itself untouched: git rev-parse master unchanged)
npm run build                                # exit 0
find dist -name index.html | sort
test -f dist/2024/01/hello/index.html && test -f dist/2025/06/mountains/index.html && echo URLS_OK
grep -c "view.jpg" dist/2024/01/hello/index.html ; test -f dist/assets/img/view.jpg && echo IMG_OK
grep -c "mybloghn" dist/2024/01/hello/index.html     # >=1
test -f dist/feed.xml && grep -c "/2024/01/hello/" dist/feed.xml && grep -c "/2025/06/mountains/" dist/feed.xml
grep -ril "unfinished" dist || echo DRAFT_ABSENT
cat netlify.toml
ls Gemfile _config.yml _layouts _posts _drafts 2>&1   # all "No such file"
git status --short                                    # clean
```
