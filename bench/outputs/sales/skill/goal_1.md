# Goal 1: Clean step and rates check

*Also read the shared rules in `tasklist.md`. Prerequisite: none.*

## Objective

Create `scripts/sales_report.py` (Python, standard library plus `openpyxl==3.1.5` only) with its clean step: read a raw monthly sales CSV, keep only the orders of one fiscal month, drop test orders, handle duplicates and bad rows, and check the rates file. Write the cleaned rows to a CSV and log every decision. `data/raw/` is never modified.

## Context

- Raw input: `data/raw/sales_2026-11.csv`, columns `order_id,date,customer_email,amount,currency` (sample only; the real November export is not in the repo and not reachable).
- Rates: `rates/fixed_rates.csv` (`currency,to_eur`: EUR 1.0, CHF 0.95). Read-only, the only source for conversion, never live rates.
- Fiscal month YYYY-MM = from the 26th of the previous month to the 25th of month YYYY-MM, both days inclusive (order 1001 of 2026-10-27 belongs to fiscal 2026-11). The cut is made in this clean step.
- Test orders: `customer_email` ending in `@example.com` (case-insensitive) are excluded.
- Refunds (negative amounts) are kept as negative amounts.
- Duplicates / bad formats: no rule from the user, handle sensibly and log: exact duplicate rows (all fields identical) are dropped once and logged; two rows with the same `order_id` but different content, an unknown currency, or a currency missing from the rates file are NOT guessed: exit non-zero with an explicit message (they could change the total, a user decision). Unparsable date or amount: reject the row, list it in the rejects log, count it in the summary.
- Environment: Windows 11, whatever Python is installed (3.14.4 seen), no internet at run time, no new dependency besides openpyxl (already installed). Tests use `unittest` from the standard library.
- Rates check (internal only, no internet): every currency used in the data has a rate; `EUR` is exactly 1.0; every rate is > 0; plausibility band for CHF 0.80 to 1.10; anything outside is printed as `RATES WARNING: ...` for the user (not fatal unless a rate is missing or not positive).

## Tasks

**1.1 Branch** — git: create and switch to a local branch `feat/sales-report` from `master` (never commit on `master`, never push).

**1.2 Clean step** — `scripts/sales_report.py`:
- Function `clean(rows, fiscal_month)` returning kept rows plus a log of decisions (period cut, tests excluded, duplicates, rejects), and a CLI `--input`, `--month YYYY-MM` (default: derived from the file name `sales_YYYY-MM.csv`), `--rates`, `--out-dir` (default `out/`).
- Write `out/clean_sales_<month>.csv` (kept rows, emails kept here) and `out/clean_log_<month>.txt` (counts and each decision). Overwriting these is fine.
- Never open `data/raw/` for writing.

**1.3 Rates check** — `scripts/sales_report.py`: function `check_rates(rates, currencies_used)` as described in Context, called by the CLI before cleaning ends.

**1.4 Tests** — `tests/test_clean.py` (`unittest`): fiscal boundaries (2026-10-25 out, 10-26 in, 11-25 in, 11-26 out), test-email exclusion, refund kept negative, exact duplicate dropped, conflicting duplicate fails, bad date/amount rejected, missing currency rate fails, rates warning for CHF = 1.5.

## Done when

Each criterion is proven by output shown in the conversation.

1. Unit tests pass — proof: `python -m unittest discover -s tests -v` → all tests listed `ok`, final line `OK`.
2. The clean step on the sample keeps exactly orders 1001, 1003, 1004 and excludes 1002 — proof: `python scripts/sales_report.py --input data/raw/sales_2026-11.csv --month 2026-11 --clean-only` then `type out\clean_sales_2026-11.csv` (or `cat`) → 3 data rows with ids 1001, 1003, 1004; and the printed log mentions 1 test order excluded.
3. Raw data untouched — proof: `git status --short data/` and `git diff --stat -- data rates` → both empty.
4. Rates check works — proof: the sample run prints a rates check line with no warning for CHF 0.95, and the unit test for CHF = 1.5 shows the `RATES WARNING`.
5. Work is on the right branch and committed locally after an OK review — proof: `git branch --show-current` → `feat/sales-report`; `git log --oneline -3` shows `goal 1: Clean step and rates check`.

## Scope

Files this goal may create or modify: `scripts/sales_report.py`, `tests/test_clean.py`, `out/` (generated files), `docs/goals/sales/tasklist.md`. Nothing else. Never touch `data/raw/` or `rates/fixed_rates.csv`.

## If blocked

If a rule seems to conflict with the data (for example a currency other than EUR/CHF), do not guess: stop, write the blocker in `tasklist.md`, report it. Default: stop, write the blocker in tasklist.md, report it.
