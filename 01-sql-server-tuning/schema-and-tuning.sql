-- ============================================================
-- 01 - SQL Server tuning sample (synthetic demo data)
-- SQL Server / T-SQL | Stored procedures, indexing, tuning
-- ============================================================
-- Run in SQL Server Developer Edition + SSMS.
-- All data is invented. No employer data.

USE master;
GO
IF DB_ID('IowaDemo') IS NOT NULL DROP DATABASE IowaDemo;
GO
CREATE DATABASE IowaDemo;
GO
USE IowaDemo;
GO

CREATE TABLE dbo.Applicants (
    ApplicantId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    Email NVARCHAR(120) NULL,
    County NVARCHAR(60) NOT NULL
);

CREATE TABLE dbo.PermitApplications (
    ApplicationId INT IDENTITY(1,1) PRIMARY KEY,
    ApplicantId INT NOT NULL REFERENCES dbo.Applicants(ApplicantId),
    PermitType NVARCHAR(60) NOT NULL,          -- e.g. Building, Electrical, Plumbing
    Status NVARCHAR(30) NOT NULL,              -- Submitted, InReview, Approved, Denied
    SubmittedDate DATE NOT NULL,
    Fee DECIMAL(10,2) NOT NULL DEFAULT 0
);

-- Sample data (synthetic)
INSERT INTO dbo.Applicants (FullName, Email, County) VALUES
('Alex Morgan', 'alex@example.test', 'Polk'),
('Jordan Lee', 'jordan@example.test', 'Linn'),
('Sam Patel', 'sam@example.test', 'Polk'),
('Casey Nguyen', 'casey@example.test', 'Johnson');

INSERT INTO dbo.PermitApplications (ApplicantId, PermitType, Status, SubmittedDate, Fee) VALUES
(1, 'Building', 'InReview', '2026-11-02', 150.00),
(2, 'Electrical', 'Submitted', '2026-11-20', 75.00),
(3, 'Building', 'Approved', '2026-10-15', 150.00),
(4, 'Plumbing', 'InReview', '2026-12-01', 90.00);
GO

-- ============================================================
-- BEFORE (slow pattern — do not use in production)
-- Why it was slow:
--  * YEAR()/MONTH() on SubmittedDate makes the filter non-sargable,
--    so SQL Server cannot seek on an index; it scans.
--  * No index on Status + SubmittedDate.
-- ============================================================
/*
CREATE PROCEDURE dbo.usp_GetApplicationsByStatus_Slow
    @Status NVARCHAR(30), @Year INT, @Month INT
AS
SELECT ApplicationId, ApplicantId, PermitType, Status, SubmittedDate, Fee
FROM dbo.PermitApplications
WHERE Status = @Status
  AND YEAR(SubmittedDate) = @Year
  AND MONTH(SubmittedDate) = @Month;
*/

-- ============================================================
-- AFTER (tuned version)
--  * Date-range filter is sargable — it can seek.
--  * Covering index lets the query find rows by Status + date
--    without a key lookup for the columns in the report.
-- ============================================================
CREATE NONCLUSTERED INDEX IX_PermitApplications_Status_SubmittedDate
ON dbo.PermitApplications (Status, SubmittedDate)
INCLUDE (PermitType, Fee);
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetApplicationsByStatus
    @Status NVARCHAR(30),
    @StartDate DATE,
    @EndDate DATE   -- exclusive end date, e.g. first day of next month
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.ApplicationId,
        a.FullName,
        a.County,
        p.PermitType,
        p.Status,
        p.SubmittedDate,
        p.Fee
    FROM dbo.PermitApplications AS p
    INNER JOIN dbo.Applicants AS a
        ON a.ApplicantId = p.ApplicantId
    WHERE p.Status = @Status
      AND p.SubmittedDate >= @StartDate
      AND p.SubmittedDate < @EndDate
    ORDER BY p.SubmittedDate DESC, p.ApplicationId DESC;
END;
GO

-- Example call: all InReview applications in November 2026
-- EXEC dbo.usp_GetApplicationsByStatus
--     @Status = 'InReview',
--     @StartDate = '2026-11-01',
--     @EndDate = '2026-12-01';

-- ============================================================
-- Reporting aggregate used by the SSRS report in folder 02.
-- GROUP BY + totals, no per-row logic in the report itself.
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.usp_GetApplicationSummaryByCounty
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        a.County,
        p.Status,
        COUNT(*) AS ApplicationCount,
        SUM(p.Fee) AS TotalFees
    FROM dbo.PermitApplications AS p
    INNER JOIN dbo.Applicants AS a
        ON a.ApplicantId = p.ApplicantId
    WHERE p.SubmittedDate >= @StartDate
      AND p.SubmittedDate < @EndDate
    GROUP BY a.County, p.Status
    ORDER BY a.County, p.Status;
END;
GO

-- Tuning notes (talk through these in the interview):
-- 1. Check the actual execution plan: seek vs. scan, logical reads.
-- 2. The index is narrow and covers the report columns; avoid
--    adding every column — that bloats the index and slows writes.
-- 3. Use TRY/CATCH + logging in production procs; add
--    parameter validation (e.g. @EndDate > @StartDate).
-- 4. For large tables, consider filtered indexes per Status,
--    and partition / archive old SubmittedDate rows.
