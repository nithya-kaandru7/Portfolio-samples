# SQL Server tuning

SQL Server, T-SQL, stored procedures, indexes, tuning.

## Files

- `schema-and-tuning.sql` — tables, sample data, two stored procedures, one index. Run in SQL Server Developer Edition and SSMS.

## What is in it

- A date-range procedure that can use an index. It uses `SubmittedDate >= @StartDate AND SubmittedDate < @EndDate`, not `YEAR()` / `MONTH()` on the column.
- A covering index on `(Status, SubmittedDate)`, with `PermitType` and `Fee` included.
- A summary procedure that groups by county and status, with counts and fee totals. The SSRS report in folder 02 uses this one, so the logic stays in SQL.

## Production notes

If a procedure is suddenly slow, I check the plan first, then statistics and the parameter values. An index is only added after the plan and logical reads show it helps.
