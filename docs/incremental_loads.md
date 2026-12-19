# Incremental loads with watermarks

## Purpose

Tables marked as `incremental` in the control table only load rows that were inserted or changed since the last successful run. Tables marked as `full` load completely every run.

## Control table

`control.LoadTable` in the Azure SQL Database `wwimporters` drives all loads.

| Column | Purpose |
| --- | --- |
| `LoadTableID` | Key, passed to `control.SetWatermark` |
| `SourceSchemaName`, `SourceTableName` | Source table in the local SQL Server |
| `LoadType` | `full` or `incremental` |
| `WatermarkColumnName` | Column that marks changes, e.g. `LastEditedWhen`; required for `incremental`, empty for `full` |
| `WatermarkValue` | Highest watermark value of the last successful load; `NULL` means "never loaded" |
| `IsActive` | Load the table or not |

Adding a table means adding a row. No pipeline changes are needed.

## Flow

1. `pl_load_all_tables` reads all active rows from `control.LoadTable` (Lookup) and calls `pl_copy_table` for each row (ForEach, batch count 3).
2. `pl_copy_table` branches on `LoadType` (If Condition):
   - **full:** copy the whole table to `raw`.
   - **incremental:**
     1. `lookup_new_watermark` reads `MAX(<watermark column>)` from the source. This is the new upper bound.
     2. `copy_incremental` copies rows with `watermark > old value AND watermark <= new upper bound` to `raw`.
     3. `set_watermark` calls `control.SetWatermark` with the new upper bound, only after the copy succeeded.

## Design decisions

- **Upper bound before the copy:** The new watermark is read before copying, not taken from the copied data afterwards. Rows changed while the copy runs fall above the upper bound and are picked up by the next run instead of being skipped.
- **Watermark only on success:** `set_watermark` runs on the success path of the copy. A failed copy leaves the old watermark in place, so the next run reloads the same range. Nothing is lost; at worst rows are loaded twice into `raw`.
- **Full precision:** `LastEditedWhen` is `datetime2(7)`. The watermark travels through ADF as text in style 121 (`CONVERT(varchar(27), …, 121)`, e.g. `2026-12-19 06:00:01.1234567`), which keeps all seven fractional digits and converts back to `datetime2(7)` without loss.
- **First run:** `COALESCE(WatermarkValue, '1900-01-01')` in the control table lookup turns a missing watermark into a start value, so the first incremental run loads everything.
- **File names:** Every run writes its own file, `<schema>_<table>_<yyyyMMdd_HHmmss>.csv`, based on `pipeline().TriggerTime`. Delta files never overwrite each other.

## Pitfalls

| Symptom | Cause | Fix |
| --- | --- | --- |
| Rows missing or loaded twice at the boundary | Watermark passed with fewer than seven fractional digits | Convert with style 121 into `varchar(27)` |
| Error 266 "Transaction count after EXECUTE indicates a mismatching number of BEGIN and COMMIT statements" | Stored procedure leaves a transaction open | A single `UPDATE` needs no explicit transaction; otherwise every path needs a `COMMIT` |
| Folder date and file date differ, or date looks like the previous day | `utcNow()` evaluated several times; all times are UTC | Use `pipeline().TriggerTime` everywhere in one run; expect UTC |
| Query fails with a syntax error near a quote | Single quotes in ADF expressions must be doubled | `'] > '''` produces `] > '` |
| `set_watermark` silently does nothing | Wrong `LoadTableID` | `control.SetWatermark` throws an error if no row was updated |

## Limitations

- **Deletes are not detected.** A watermark only sees rows that still exist. Detecting deletes needs Change Data Capture or a full comparison.
- **The source must maintain the watermark column.** If a process changes rows without updating `LastEditedWhen`, those changes are never loaded.

## Test

1. Run `pl_load_all_tables`: incremental tables load completely, `WatermarkValue` is set.
2. Run `EXEC Simulation.GenerateDailyOrders;` on the local SQL Server.
3. Run `pl_load_all_tables` again: the new `Sales.Orders` file contains only the new and changed orders.
4. Force a failure in the copy (e.g. a wrong column name in the query): `WatermarkValue` stays unchanged.