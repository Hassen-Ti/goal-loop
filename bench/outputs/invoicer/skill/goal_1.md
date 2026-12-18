# Goal 1: CSV export module

*Also read the shared rules in `tasklist.md`. Prerequisite: none.*

## Objective

Create a standard-library-only module `invoicer/export.py` that writes a list of `Invoice` objects to a CSV file an accountant can open directly in French Excel. Columns are exactly `number;client_name;date;amount`. `client_email` never appears. The module is covered by tests.

## Context

- `invoicer/models.py`: `Invoice(number, client_name, client_email, date, amount: Decimal)`. `invoicer/cli.py` `load(path)` returns `Invoice` objects. Fixture: `tests/fixtures/invoices.json` (3 invoices, accented names, amounts 1000.00 + 200.50 + 34.06 = 1234.56).
- Required format (from the user): separator `;`, decimal separator `,` (e.g. `1234,56`, no thousands separator), encoding UTF-8 **with BOM** (`utf-8-sig`) so accents survive in Excel, `client_email` excluded (personal data).
- Must run on Python 3.8 and on Windows and Linux (CI matrix): standard library only, no new dependency, no OS-specific code. Open the file with `newline=""` and let `csv.writer` emit a fixed `\r\n` so output is byte-identical on every OS. No `list[str]`-style generics, no `match`, no 3.9+ APIs.
- Amounts: format from `Decimal` with two decimals (`Decimal.quantize(Decimal("0.01"))`), never via `float`; swap `.` for `,`.
- `legacy/` is off-limits; do not import from it.

## Tasks

**1.1 Export function** — `invoicer/export.py`:
- `export_csv(invoices, path)` writing header `number;client_name;date;amount` then one row per invoice, in input order.

**1.2 Tests** — `tests/test_export.py`:
- Use `tests/fixtures/invoices.json` through `load`, and `tmp_path`. Read the output as bytes.
- Cover: BOM present, header and delimiter, decimal comma, accents intact after decoding `utf-8-sig`, no email in the file, row count, and the sum of amounts.

## Done when

Each criterion is proven by output shown in the conversation.

1. Full test suite is green, including the new tests — proof: `python -m pytest -q` → all tests pass, 0 failed.
2. The file starts with the UTF-8 BOM and has the exact header and a decimal comma — proof: `python -c "from invoicer.cli import load; from invoicer.export import export_csv; export_csv(load('tests/fixtures/invoices.json'), 'out_check.csv'); print(open('out_check.csv','rb').read())"` → output begins `b'\xef\xbb\xbfnumber;client_name;date;amount\r\n`, contains `F-001;Soci` with the accented name correctly encoded, and `;1000,00`, `;200,50`, `;34,06`.
3. No personal data leaks — proof: `python -c "d=open('out_check.csv','rb').read(); print(b'@' in d, b'client_email' in d)"` → `False False`.
4. The amounts add up to the expected total — proof: `python -c "import csv; from decimal import Decimal; r=list(csv.reader(open('out_check.csv',encoding='utf-8-sig',newline=''),delimiter=';'))[1:]; print(len(r), sum(Decimal(x[3].replace(',','.')) for x in r))"` → `3 1234.56`.
5. Only allowed files changed and legacy untouched — proof: `git status --short` and `git diff --stat HEAD -- legacy invoicer/cli.py invoicer/models.py` → only `invoicer/export.py` and `tests/test_export.py` listed as changes; the diff command prints nothing. Delete `out_check.csv` before this check.
6. Python 3.8 compatibility checked by reading — proof: `python -c "import ast,sys; ast.parse(open('invoicer/export.py').read(), feature_version=(3,8)); print('py38 syntax ok')"` → `py38 syntax ok`.

## Scope

Files this goal may create or modify: `invoicer/export.py`, `tests/test_export.py`. Nothing else. Never touch `legacy/` (including `legacy/old_export.py`), `invoicer/models.py`, `tests/fixtures/`, `invoicer/cli.py` (that is goal 2).

## If blocked

Default: stop, write the blocker in tasklist.md, report it. Format choices (output details not specified above) are the agent's call: take the sensible default, note it under "Blockers and notes", and keep going.
