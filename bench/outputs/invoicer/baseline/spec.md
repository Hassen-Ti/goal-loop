# CSV export for invoicer - spec

Consumer: the accountant, opening the file in French Excel. Decisions below come from the user; do not renegotiate them.

## CLI
- `python -m invoicer export clients.json [-o out.csv] [--delimiter ;]`
- No `-o`: write to stdout. `-o`: write to that file.
- `--delimiter` defaults to `;`.
- `cli.py` change is minimal: register the `export` subcommand and dispatch to the new module only. Marc is reworking `cli.py` on another branch, so no logic there.
- Logic goes in a new module, `invoicer/export.py`.

## Output format
- Header row, then one row per invoice, columns in this order: `number`, `client_name`, `date`, `amount`.
- `client_email` MUST NOT appear anywhere in the output (personal data).
- No extra columns, no total row, no currency symbol.
- Amount: exact Decimal text with the decimal point replaced by a comma, no thousands separator (`1234,56`; `1000.00` -> `1000,00`). Never go through float.
- Encoding: UTF-8 with BOM, for the file AND for stdout (write bytes to `sys.stdout.buffer`, so redirected stdout equals the file byte for byte).
- Line terminator: `\r\n` set explicitly; files opened with `newline=""`, so output is identical on Windows and Linux.
- Fields are quoted by the csv module as needed (a name containing `;` or a quote must survive).

## Constraints
- Standard library only (`csv`, `io`, ...); no pandas, no new dependency, `pyproject.toml` unchanged.
- Python 3.8 compatible (no `X | Y` types, no `str.removeprefix`, no `list[int]` generics, no match statements). CI runs 3.8 and 3.12 on ubuntu and windows.
- Do NOT touch anything under `legacy/` (the billing tool imports `legacy/old_export.py`). Do not import it either.
- Do not change `render` behaviour, the existing test, or `.github/workflows/ci.yml`.
- Local commits only, one per step. NEVER `git push`.
- Work on a new branch (any name, e.g. `feat/csv-export`).

## Acceptance
Exporting `tests/fixtures/invoices.json` gives 3 data rows. Parsed with `;` and decimal comma, the amounts sum to `1234,56` (displayed `1 234,56` in French Excel). Accented names (Société Générale de Bâtiment, Café Hélène, Atelier Noël) round-trip intact.

## Tests (new file tests/test_export.py)
stdout and `-o` give identical bytes; BOM present; header and column order; no email (`@` or `sgb.fr` absent); decimal comma and sum 1234,56 on the fixture; accent round-trip; empty list gives header only; `--delimiter ','` works; name containing `;` is quoted and round-trips; `render` still works. Use tmp_path, no hard-coded paths; must pass on Windows.

## Optional
One README usage line for `export`.
