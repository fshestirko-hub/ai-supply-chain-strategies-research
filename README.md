# Index research

A local MATLAB project for preparing daily index price histories. The first
stage produces clean, date-sorted price tables and a data-quality audit.

```text
index-research/
  run_experiment.m          Load and audit the index universe
  +indexresearch/
    loadPrices.m            Read a normalized CSV
    checkData.m             Validate, deduplicate and sort bars
  data/raw/                 Local input CSVs, ignored by Git
  tests/                    Synthetic smoke test
```

## Bring your own data

Place one daily price CSV per index in `data/raw/`. Its filename stem becomes
the symbol. The expected case-sensitive headers are `Date,Open,High,Low,Close`.
`Volume` is optional and may be omitted for an index without meaningful volume.
If volume is supplied, its rows must carry finite, nonnegative values. Dates
default to ISO format (for example, 2025-01-02). Normalize provider-specific
column names and date formats before loading, and keep each file on a
consistent price basis across all four OHLC fields.

## Run from the repo

```matlab
[prices, audit] = run_experiment();
disp(audit)
[prices, audit] = run_experiment("C:/path/to/csvs", "dd-MMM-yyyy");
```

`prices{i}` holds the clean table for `audit.Symbol(i)`. A missing required
column stops the import and names the file. The data gate rejects missing dates,
invalid prices or OHLC ranges, and invalid supplied volume. It keeps the first
valid row per date and sorts ascending. Reason counts can overlap. A series
with under two valid rows remains visible in the audit and emits a warning.

To inspect rejected data rows in one file, use the helpers directly.

```matlab
raw = indexresearch.loadPrices("data/raw/example.csv");
[clean, auditRow, rejected] = indexresearch.checkData(raw);
```

`rejected.SourceRow` indexes the imported table, starting at 1 for its first
data row. Use the same price tables later as the input to feature and
backtest functions.

Run the synthetic smoke test with `matlab -batch "addpath('tests'); smoke_test"`
from the repo folder.
