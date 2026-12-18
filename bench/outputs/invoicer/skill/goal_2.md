# Goal 2: `export` subcommand and final proof

*Also read the shared rules in `tasklist.md`. Prerequisite: goal 1 with an OK review.*

## Objective

Register an `export` subcommand in `invoicer/cli.py` that calls `export_csv` from goal 1, with a minimal diff (a colleague, Marc, is reworking `cli.py` on another branch). Prove the end-to-end result on the real fixture and document the command.

## Context

- `cli.py` today: argparse with a `render` subparser and `if a.cmd == "render":` branch. Keep the change to the smallest possible addition: one import, one subparser (`export`, positional `path`, `-o/--output` defaulting to `invoices.csv`), one `elif` branch calling `export_csv(load(a.path), a.output)`. Do not reformat, reorder or refactor anything else in the file.
- Command name and default output path are the agent's call; defaults above apply.
- The user's own final check is to open the export of `tests/fixtures/invoices.json` in French Excel, seeing 3 invoices and a total of 1 234,56. The agent cannot open Excel: it proves the same facts from the bytes and parsed content instead, and tells the user to do the Excel check themselves.
- `legacy/` is off-limits.

## Tasks

**2.1 Subcommand** — `invoicer/cli.py`:
- Add the `export` subparser and its dispatch branch as described.

**2.2 CLI test** — `tests/test_cli.py`:
- Add a test running `main(["export", "tests/fixtures/invoices.json", "-o", str(tmp_path / "o.csv")])` and checking the file exists with 3 data rows. Keep `test_load` unchanged.

**2.3 README** — `README.md`:
- Add one line documenting `python -m invoicer export clients.json -o invoices.csv` and the format (`;`, decimal comma, UTF-8 BOM, no email).

## Done when

Each criterion is proven by output shown in the conversation.

1. Full suite green — proof: `python -m pytest -q` → all tests pass, 0 failed.
2. The command works end to end — proof: `python -m invoicer export tests/fixtures/invoices.json -o final_check.csv` → exit code 0, then `python -c "print(open('final_check.csv','rb').read())"` → starts with `b'\xef\xbb\xbfnumber;client_name;date;amount\r\n`, 3 data rows with `1000,00`, `200,50`, `34,06`.
3. No personal data and the right total — proof: `python -c "import csv; from decimal import Decimal; d=open('final_check.csv','rb').read(); r=list(csv.reader(open('final_check.csv',encoding='utf-8-sig',newline=''),delimiter=';'))[1:]; print(b'@' in d, len(r), sum(Decimal(x[3].replace(',','.')) for x in r))"` → `False 3 1234.56`.
4. `cli.py` diff is minimal — proof: `git diff --numstat -- invoicer/cli.py` (run before the goal's commit) → at most 8 added lines and 0 deleted lines.
5. Legacy and model untouched — proof: `git diff --stat -- legacy invoicer/models.py tests/fixtures` → prints nothing.
6. `render` still works — proof: `python -m invoicer render tests/fixtures/invoices.json` → prints `render F-001`, `render F-002`, `render F-003`.
7. Final line to the user — proof: the final message shows the output of criteria 2 and 3 and asks the user to open `final_check.csv` in French Excel (expect 3 invoices, total 1 234,56), then deletes `final_check.csv` only after showing it.

## Scope

Files this goal may create or modify: `invoicer/cli.py`, `tests/test_cli.py`, `README.md`. Temporary `final_check.csv` (delete after the proof). Nothing else. Never touch `legacy/`.

## If blocked

Default: stop, write the blocker in tasklist.md, report it. If the `cli.py` addition cannot stay within 8 added lines, take the smallest working version, note it under "Blockers and notes", and keep going.
