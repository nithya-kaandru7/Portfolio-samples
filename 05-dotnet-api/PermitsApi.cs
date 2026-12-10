// .NET / ASP.NET Core — REST API sample (synthetic demo)
// Calls dbo.usp_GetApplicationsByStatus from folder 01.
// No real connection string is included.

using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using System.Data;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();
var app = builder.Build();

// Middleware (concept): log a correlation ID per request, and
// return a consistent error shape for unhandled exceptions.
// In a real app this lives in its own middleware class.
app.Use(async (context, next) =>
{
    context.Response.Headers["X-Correlation-Id"] =
        context.Request.Headers["X-Correlation-Id"].FirstOrDefault()
        ?? Guid.NewGuid().ToString();
    await next();
});

app.MapControllers();
app.Run();

[ApiController]
[Route("api/[controller]")]
public class ApplicationsController : ControllerBase
{
    private readonly string _connectionString;
    public ApplicationsController(IConfiguration config)
        => _connectionString = config.GetConnectionString("IowaDemo")!;

    // GET /api/applications?status=InReview&start=2026-11-01&end=2026-12-01&page=1&pageSize=25
    [HttpGet]
    public async Task<IActionResult> Get(
        [FromQuery] string status,
        [FromQuery] DateOnly start,
        [FromQuery] DateOnly end,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 25)
    {
        var allowed = new[] { "Submitted", "InReview", "Approved", "Denied" };
        if (!allowed.Contains(status))
            return BadRequest(new { error = new { code = "InvalidStatus", message = "Status must be Submitted, InReview, Approved, or Denied." } });
        if (end <= start)
            return BadRequest(new { error = new { code = "InvalidDateRange", message = "End date must be after start date." } });

        page = Math.Max(1, page);
        pageSize = Math.Clamp(pageSize, 1, 100); // cap: never return an unbounded list

        await using var conn = new SqlConnection(_connectionString);
        await using var cmd = new SqlCommand("dbo.usp_GetApplicationsByStatus", conn)
        {
            CommandType = CommandType.StoredProcedure,
            CommandTimeout = 30
        };
        cmd.Parameters.AddWithValue("@Status", status);
        cmd.Parameters.AddWithValue("@StartDate", start.ToDateTime(TimeOnly.MinValue));
        cmd.Parameters.AddWithValue("@EndDate", end.ToDateTime(TimeOnly.MinValue));

        await conn.OpenAsync();
        await using var reader = await cmd.ExecuteReaderAsync();
        var rows = new List<object>();
        while (await reader.ReadAsync())
        {
            rows.Add(new
            {
                ApplicationId = reader.GetInt32(0),
                FullName = reader.GetString(1),
                County = reader.GetString(2),
                PermitType = reader.GetString(3),
                Status = reader.GetString(4),
                SubmittedDate = reader.GetDateTime(5),
                Fee = reader.GetDecimal(6)
            });
        }
        // Pagination would use OFFSET/FETCH in SQL in production;
        // this sample returns the proc result and documents the cap above.
        return Ok(new { page, pageSize, count = rows.Count, items = rows });
    }
}
