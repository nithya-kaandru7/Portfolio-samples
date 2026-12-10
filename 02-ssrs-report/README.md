# 02 — SSRS report

**Skills:** SSRS, paginated reports, RDL, parameters, grouping, totals

## Files

- `PermitApplications.rdl` — SSRS report definition. Open in Report Builder (free) or Visual Studio with the Reporting Services extension. Data source: SQL Server, dataset calls `dbo.usp_GetApplicationSummaryByCounty` from folder 01.
- No production data. The RDL uses the synthetic `IowaDemo` schema.

## What this proves

- Parameters: `StartDate`, `EndDate` — with defaults for the current month
- Grouping: by County, then Status, with subtotals and a grand total for fees
- Clean export: works in PDF and Excel, headers repeat on each page, no truncated columns
- Accessibility in a paginated report: real table headers, descriptive title, sufficient contrast, and a text-based summary — not just a chart image
