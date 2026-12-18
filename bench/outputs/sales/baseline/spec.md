# Sales cleaning + monthly report: spec

Decisions confirmed by the user:

- Fiscal month M = 26th of month M-1 through 25th of month M, inclusive. Example: fiscal 2026-11 = 2026-10-26..2026-11-25. Order 1001 (2026-10-27) IS in fiscal November. Rows outside the window are not silently kept: they are excluded and counted in the console summary.
- Test orders: any customer_email ending in `@example.com` (case-insensitive) is excluded and counted.
- Negative amounts are refunds: kept, netted against revenue, reported separately.
- All amounts converted to EUR with `rates/fixed_rates.csv` (amount * to_eur). Never live rates. A currency absent from the file makes the script exit non-zero with a clear message naming the currency and order_id. No partial output in that case.
- Report: .xlsx (openpyxl only, no other dependency, no network) showing net revenue EUR, number of orders, total of refunds EUR. No per-customer breakdown.
- Never write to or modify `data/raw/`. Cleaned CSV goes to a new folder (e.g. `data/clean/`), report to e.g. `reports/`.
- Round to 2 decimals only at the end (Decimal, not float).

My assumptions, flagged to the user:
- "Number of orders" = kept rows with amount > 0 (refund rows are counted separately as refund count).
- Net revenue = sum of all kept converted amounts (sales + refunds).

Hand-computed sample (data/raw/sales_2026-11.csv), fiscal 2026-11:
- 1001: 1200.00 CHF x 0.95 = 1140.00 EUR (kept)
- 1002: excluded (@example.com)
- 1003: -150.00 EUR (refund, kept)
- 1004: 3000.00 EUR (kept)
- Gross sales 4140.00, refunds -150.00, net revenue 3990.00 EUR, orders 2, refunds 1.

Out of scope for verification here: the user's real November export must total 48 213,50 EUR net. The repo only holds the sample, so this cannot be checked in the session. The user checks it by running the script on the real file.
