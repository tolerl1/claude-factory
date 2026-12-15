# Data, imports, and scripts: what to check

Read when the feature imports, transforms, or reports on data, or adds a script or CLI.

- **Messy input:** blank rows, extra or missing columns, odd encodings, duplicates, and the same
  file imported twice.
- **Numbers and dates:** exact decimals for money, rounding stated once, time zones, daylight
  saving, and dates in more than one format.
- **Partial runs:** a run that stops halfway can be rerun without doubling data.
- **Scale:** the largest realistic input, not only the sample file.
- **Privacy:** real data never in tests, fixtures, logs, or commits; use made-up data.
- **Output:** totals that reconcile with the input, and a clear summary of what was skipped and
  why.
- **CLI use:** helpful errors, a dry-run option for anything destructive, and exit codes scripts
  can rely on.
