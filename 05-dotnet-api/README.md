# 05 — .NET REST API + middleware

**Skills:** .NET, ASP.NET Core, REST APIs, middleware integrations, logging, production support

## Files

- `PermitsApi.cs` — a small, readable API sample: a `GET /api/applications` endpoint with validation, pagination, consistent errors, and a correlation-ID middleware note. It calls the tuned stored procedure from folder 01 — it does not inline SQL in the controller.

## What this proves

- Input validation before any database call (status must be a known value, dates must be a valid range)
- Pagination (`page`, `pageSize`, capped at 100) so a report caller cannot ask for a million rows
- Consistent error shape: `{ "error": { "code": "...", "message": "..." } }` with the right HTTP status
- Correlation IDs in logs, so support can trace one request from API → SQL → SSRS
- Separation: controller → service → SQL stored procedure. No business logic in the controller.
