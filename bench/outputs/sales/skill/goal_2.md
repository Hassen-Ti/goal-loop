# Goal 2: Convert, aggregate, and write the CFO report

*Also read the shared rules in `tasklist.md`. Prerequisite: goal 1 with an OK review.*

## Objective

Extend `scripts/sales_report.py` so that the cleaned rows are converted to EUR with `rates/fixed_rates.csv`, aggregated, and written to an `.xlsx` report for the CFO showing net revenue in EUR, the number of orders and the total of refunds.

## Context

- Goal 1 delivered the clean step, `out/clean_sales_<month>.csv` and the rates check.
- Choices made without the user (to list as assumptions in the summary, all logged by the script):
  - Conversion per row: `amount * to_eur`, rounded half-up to 2 decimals with `decimal.Decimal` (no floats); totals are the sum of the rounded rows.
  - Amounts are taken as given, no tax adjustment (tax-inclusive or not is unknown, so nothing is added or removed).
  - Net revenue = sum of all converted amounts (positive orders plus refunds, which are negative).
  - Number of orders = number of distinct `order_id` with a positive amount; refunds are counted separately (number of refund rows) and not in the order count.
  - Refunds total = sum of converted negative amounts (a negative number).
- Report: one workbook `out/report_<month>.xlsx`, French labels for the CFO, sheet "Synthèse" with: period (e.g. `26/10/2026 au 25/11/2026`), "Chiffre d'affaires net (EUR)", "Nombre de commandes", "Nombre de remboursements", "Total des remboursements (EUR)"; a second sheet "Détail" with order_id, date, currency, original amount, rate, amount EUR. No customer emails anywhere in the workbook. Money cells are real numeric cells with Excel number format `#,##0.00\ "€"` (displays `48 213,50 €` in a French locale).
- Library: `openpyxl==3.1.5`, check its official documentation before writing code.

## Tasks

**2.1 Convert and aggregate** — `scripts/sales_report.py`: functions `convert(rows, rates)` and `aggregate(converted)` returning net revenue, order count, refund count and refunds total as `Decimal`.

**2.2 Report writer** — `scripts/sales_report.py`: function `write_report(summary, converted, path)`; CLI writes `out/report_<month>.xlsx` and prints a one-line summary with the French format (e.g. `Net: 3 990,00 €`).

**2.3 Tests** — `tests/test_report.py`: sample numbers, rounding half-up case (e.g. 0.005 EUR edge), refunds not counted as orders, no email in workbook, number format on money cells.

## Done when

Each criterion is proven by output shown in the conversation.

1. All tests pass — proof: `python -m unittest discover -s tests -v` → all `ok`, final line `OK`.
2. The sample gives the expected figures, computed by hand: 1001 = 1200.00 CHF x 0.95 = 1140.00; 1003 = -150.00; 1004 = 3000.00; net 3990.00 EUR, 2 orders, 1 refund of -150.00 EUR — proof: `python scripts/sales_report.py --input data/raw/sales_2026-11.csv --month 2026-11` → printed summary shows `3 990,00 €`, 2 orders, 1 refund, `-150,00 €`.
3. The workbook holds those values — proof: `python -c "import openpyxl; wb=openpyxl.load_workbook('out/report_2026-11.xlsx'); [print(ws.title, [[c.value for c in r] for r in ws.iter_rows()]) for ws in wb]"` → the Synthèse sheet shows 3990, 2, 1, -150 and the period; no `@` character in any cell.
4. Money format — proof: `python -c "import openpyxl; ws=openpyxl.load_workbook('out/report_2026-11.xlsx')['Synthèse']; print([c.number_format for r in ws.iter_rows() for c in r if isinstance(c.value,(int,float))])"` → includes the `€` format.
5. Raw data and rates untouched, goal committed — proof: `git diff --stat -- data rates` → empty; `git log --oneline -3` shows `goal 2: Convert, aggregate, and write the CFO report`.

## Scope

Files this goal may create or modify: `scripts/sales_report.py`, `tests/test_report.py`, `out/` (generated files), `docs/goals/sales/tasklist.md`. Nothing else. Never touch `data/raw/` or `rates/fixed_rates.csv`.

## If blocked

If a rounding or counting choice cannot be made without changing what the user would see as the total, stop and write the blocker. Default: stop, write the blocker in tasklist.md, report it.
