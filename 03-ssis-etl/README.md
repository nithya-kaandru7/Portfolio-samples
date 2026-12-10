# 03 — SSIS / ETL

**Skills:** SSIS, ETL, staging, data cleansing, logging, error handling

## What this is

A documented ETL design for loading permit applications from a CSV extract into the `IowaDemo` staging tables, then into `dbo.PermitApplications`.

## Flow

1. **Extract:** Flat File Source — `permit_applications.csv` (synthetic, in this folder's design notes). Columns: ApplicantName, Email, County, PermitType, Status, SubmittedDate, Fee.
2. **Stage:** Load as-is into `stg.PermitApplicationsRaw`, with a `BatchId`, `LoadedDate`, and row number. Never transform in the source step.
3. **Cleanse:** Derived Column + Lookup
   - Trim names, normalise county casing, validate email format (bad rows go to an error table, not dropped silently)
   - Lookup `PermitType` and `Status` against reference tables; unmatched values go to `stg.PermitApplications_Errors` with a reason
   - Convert `Fee` to `DECIMAL(10,2)`; reject negative fees to errors
4. **Load:** OLE DB Destination into `dbo.PermitApplications` in a transaction, with row counts logged per step.
5. **Log / audit:** SSIS logging + a `dbo.EtlBatchLog` table — BatchId, start/end, rows read / loaded / errored, and the package version.

## Error handling

- Bad rows are quarantined, not lost. The package succeeds with warnings and the error table tells support exactly which rows failed and why.
- Re-running a batch is idempotent: staging is truncated per BatchId, and the load checks for existing `ApplicationId` / source keys before inserting.
