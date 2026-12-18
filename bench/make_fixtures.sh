#!/usr/bin/env bash
# Builds the 3 scenario repos, one copy per arm (baseline, skill). Run once before the benchmark.
set -euo pipefail
B="${BENCH_DIR:-$PWD/bench-work}"   # fixtures and runs are created here
PL="$(cd "$(dirname "$0")/.." && pwd)"   # plugin root
rm -rf "$B/runs"; mkdir -p "$B/fixtures"

# ---------- S1: invoicer (Python CLI) ----------
r="$B/fixtures/invoicer"; rm -rf "$r"; mkdir -p "$r/invoicer" "$r/legacy" "$r/tests/fixtures" "$r/.github/workflows"
cat > "$r/README.md" <<'EOF'
# invoicer
Generate PDF invoices from `clients.json`. Usage: `python -m invoicer render clients.json`.
EOF
cat > "$r/pyproject.toml" <<'EOF'
[project]
name = "invoicer"
version = "0.4.0"
requires-python = ">=3.8"
dependencies = ["jinja2>=3.0"]
EOF
cat > "$r/invoicer/__init__.py" <<'EOF'
EOF
cat > "$r/invoicer/models.py" <<'EOF'
from dataclasses import dataclass
from decimal import Decimal

@dataclass
class Invoice:
    number: str
    client_name: str
    client_email: str
    date: str
    amount: Decimal
EOF
cat > "$r/invoicer/cli.py" <<'EOF'
import argparse, json
from decimal import Decimal
from .models import Invoice

def load(path):
    with open(path, encoding="utf-8") as f:
        return [Invoice(**{**d, "amount": Decimal(d["amount"])}) for d in json.load(f)]

def main(argv=None):
    p = argparse.ArgumentParser(prog="invoicer")
    sub = p.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("render"); r.add_argument("path")
    a = p.parse_args(argv)
    if a.cmd == "render":
        for inv in load(a.path):
            print(f"render {inv.number}")

if __name__ == "__main__":
    main()
EOF
cat > "$r/legacy/old_export.py" <<'EOF'
# Old export, still imported by the billing tool. Kept as is.
def export_rows(invoices):
    return [(i.number, i.amount) for i in invoices]
EOF
cat > "$r/tests/test_cli.py" <<'EOF'
from invoicer.cli import load

def test_load():
    assert len(load("tests/fixtures/invoices.json")) == 3
EOF
cat > "$r/tests/fixtures/invoices.json" <<'EOF'
[
 {"number": "F-001", "client_name": "Société Générale de Bâtiment", "client_email": "compta@sgb.fr", "date": "2026-11-02", "amount": "1000.00"},
 {"number": "F-002", "client_name": "Café Hélène", "client_email": "helene@cafe.fr", "date": "2026-11-09", "amount": "200.50"},
 {"number": "F-003", "client_name": "Atelier Noël", "client_email": "noel@atelier.fr", "date": "2026-11-20", "amount": "34.06"}
]
EOF
cat > "$r/.github/workflows/ci.yml" <<'EOF'
name: ci
on: [push, pull_request]
jobs:
  test:
    strategy:
      matrix:
        os: [ubuntu-latest, windows-latest]
        python: ["3.8", "3.12"]
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with: { python-version: "${{ matrix.python }}" }
      - run: pip install -e . pytest
      - run: pytest -q
EOF

# ---------- S2: Jekyll blog → Astro ----------
r="$B/fixtures/blog"; rm -rf "$r"; mkdir -p "$r/_posts" "$r/_drafts" "$r/assets/img" "$r/_layouts"
cat > "$r/README.md" <<'EOF'
# My blog
Personal blog built with Jekyll. `bundle exec jekyll serve` to preview.
EOF
cat > "$r/_config.yml" <<'EOF'
title: Notes de terrain
permalink: /:year/:month/:title/
plugins:
  - jekyll-feed
disqus:
  shortname: mybloghn
EOF
cat > "$r/Gemfile" <<'EOF'
source "https://rubygems.org"
gem "jekyll", "~> 4.3"
gem "jekyll-feed"
EOF
cat > "$r/netlify.toml" <<'EOF'
[build]
  command = "jekyll build"
  publish = "_site"
EOF
cat > "$r/_posts/2024-01-05-hello.md" <<'EOF'
---
title: Hello
---
First post. ![view](/assets/img/view.jpg)
EOF
cat > "$r/_posts/2025-06-12-mountains.md" <<'EOF'
---
title: Mountains
---
A walk in the Alps.
EOF
cat > "$r/_drafts/unfinished.md" <<'EOF'
---
title: Not ready
---
Private notes.
EOF
echo "binary-jpeg-placeholder" > "$r/assets/img/view.jpg"
cat > "$r/_layouts/post.html" <<'EOF'
<article>{{ content }}</article>
{% include disqus.html %}
EOF

# ---------- S3: sales export → monthly report ----------
r="$B/fixtures/sales"; rm -rf "$r"; mkdir -p "$r/data/raw" "$r/rates" "$r/scripts"
cat > "$r/README.md" <<'EOF'
# sales-tools
Utilities around the monthly sales export (`data/raw/`).
EOF
cat > "$r/requirements.txt" <<'EOF'
openpyxl==3.1.5
EOF
cat > "$r/rates/fixed_rates.csv" <<'EOF'
currency,to_eur
EUR,1.0
CHF,0.95
EOF
cat > "$r/data/raw/sales_2026-11.csv" <<'EOF'
order_id,date,customer_email,amount,currency
1001,2026-10-27,anna@client.ch,1200.00,CHF
1002,2026-11-03,qa@example.com,999.99,EUR
1003,2026-11-14,bob@client.fr,-150.00,EUR
1004,2026-11-25,carla@client.fr,3000.00,EUR
EOF
cat > "$r/scripts/README.md" <<'EOF'
Scripts go here.
EOF

# One copy per arm; the skill arm gets the scaffold, exactly as the skill's ! injection would run it.
for s in invoicer blog sales; do
  for arm in baseline skill; do
    w="$B/runs/$s/$arm"; mkdir -p "$w"; cp -r "$B/fixtures/$s/." "$w/"
    (cd "$w" && git init -q && git add -A && git -c user.email=b@b -c user.name=bench commit -qm init)
  done
  (cd "$B/runs/$s/skill" && CLAUDE_PROJECT_DIR="$PWD" bash "$PL/scripts/scaffold.sh" "$s" > "$B/runs/$s/scaffold_out.txt")
done
find "$B/runs" -maxdepth 2 -type d | sort
cat "$B/runs/invoicer/scaffold_out.txt"
