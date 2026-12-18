# Goal 3: Real-file check, run command and handover

*Also read the shared rules in `tasklist.md`. Prerequisite: goal 2 with an OK review.*

## Objective

Make the script verifiable by the user on the real November export (which the agent cannot see): add an `--expected` check against the user's manual figure 48 213,50 €, document the run command, and prove the check logic on a synthetic file that totals exactly 48 213,50 €.

## Context

- The user's proof: the real November export must total 48 213,50 € (net of refunds, `@example.com` removed, CHF converted at the file's rate, fiscal period 26 Oct to 25 Nov inclusive). The repo has only a sample and the user gave no path to the real file, so the final check on the real file is run by the user.
- If the script's total differs from the expected figure on the real file, no choice may be made to force it: the script exits with code 2 and a clear message, and the user is asked.
- Run command, for the user: `python scripts/sales_report.py --input <path to real sales_2026-11.csv> --month 2026-11 --expected 48213.50`.
- No internet at run time, Windows 11, no new dependency besides openpyxl. No emailing of the report (would need the user's approval first, out of scope).

## Tasks

**3.1 Expected-total check** — `scripts/sales_report.py`: option `--expected <decimal with dot>`; after aggregation compare with net revenue to the cent; print `MATCH: 48 213,50 €` and exit 0, or `MISMATCH: got X, expected Y (difference Z)` and exit 2. The report is still written in both cases.

**3.2 Synthetic proof** — `tests/test_expected.py`: build a temporary raw file (with EUR and CHF rows, a refund, a test order, an out-of-period order) whose correct net is exactly 48 213,50 € by hand computation, and test both MATCH and MISMATCH paths.

**3.3 Handover doc** — `scripts/README.md`: purpose, the run command, outputs in `out/`, the cleaning and rounding rules, the assumptions (tax treatment as given, order count definition, French labels), what exit code 2 means, the internal rates check and its warnings.

**3.4 Full run** — run the complete test suite and the sample end to end.

## Done when

Each criterion is proven by output shown in the conversation.

1. Whole test suite passes — proof: `python -m unittest discover -s tests -v` → all `ok`, final line `OK`.
2. Check passes on a file totalling 48 213,50 € — proof: the test output for the MATCH test plus a CLI run on the synthetic file (`python scripts/sales_report.py --input <synthetic file> --month 2026-11 --expected 48213.50`) → `MATCH: 48 213,50 €`, then `echo %ERRORLEVEL%` (or `echo $?`) → `0`.
3. Check fails loudly on the sample — proof: `python scripts/sales_report.py --input data/raw/sales_2026-11.csv --month 2026-11 --expected 48213.50` → a `MISMATCH` line with got 3 990,00 €, then exit code `2`.
4. The README gives the user's run command — proof: `type scripts\README.md` (or `cat`) → shows the command with `--expected 48213.50`.
5. Raw data and rates untouched, no push, committed — proof: `git diff --stat -- data rates` → empty; `git log --oneline -4` shows `goal 3: Real-file check, run command and handover`; `git remote -v` → empty or no push was done.
6. Final deliverable shown — proof: `python scripts/sales_report.py --input data/raw/sales_2026-11.csv --month 2026-11` then the final message → the sample summary (`3 990,00 €`) is printed and the message quotes the user's run command with `--expected 48213.50` and states that the 48 213,50 € check on the real file is still to be run by the user.

## Scope

Files this goal may create or modify: `scripts/sales_report.py`, `scripts/README.md`, `tests/test_expected.py`, `out/` (generated files), `docs/goals/sales/tasklist.md`. Nothing else. Never touch `data/raw/` or `rates/fixed_rates.csv`.

## If blocked

If a real-file figure is needed that the agent cannot reach, do not fake it: deliver the script with the `--expected` check and hand the final run to the user. Otherwise: stop, write the blocker in tasklist.md, report it.
