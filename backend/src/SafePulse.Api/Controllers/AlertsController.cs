using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Api.Extensions;
using SafePulse.Application.Common;
using SafePulse.Application.Symptoms;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Route("api/v1/alerts")]
[Authorize]
public sealed class AlertsController(
    SafePulseDbContext dbContext,
    IConfiguration configuration) : ControllerBase
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<RiskAlertDto>>> GetAlerts(
        [FromQuery] string? status = null,
        CancellationToken cancellationToken = default)
    {
        var userId = User.GetUserId();
        var query = dbContext.RiskAlerts
            .AsNoTracking()
            .Where(a => a.UserId == userId);

        if (!string.IsNullOrWhiteSpace(status))
        {
            if (!Enum.TryParse<RiskAlertStatus>(status, ignoreCase: true, out var parsedStatus))
            {
                throw new AppException("Invalid alert status filter.", 400, "invalid_alert_status");
            }
            query = query.Where(a => a.Status == parsedStatus);
        }

        var items = await query
            .OrderByDescending(a => a.CreatedAtUtc)
            .ToListAsync(cancellationToken);

        var emergencyNumber = configuration["Emergency:Number"] ?? "123";
        return Ok(items.Select(a => MapDto(a, emergencyNumber)).ToList());
    }

    [HttpPost("simulate")]
    public async Task<ActionResult<RiskAlertDto>> SimulateEarlyWarning(CancellationToken cancellationToken)
    {
        var demoEnabled = configuration.GetValue<bool>("Features:EnableDemoSimulation");

        if (!demoEnabled)
        {
            return NotFound();
        }

        var userId = User.GetUserId();
        var reasons = new List<AlertReasonDto>
        {
            new("نبض القلب مرتفع", "تم تسجيل نبض أعلى من المعتاد لفترة.", "Elevated heart rate", "Heart rate recorded above normal baseline."),
            new("نشاط غير معتاد", "لاحظنا تغيير في نشاطك الأخير.", "Unusual activity", "Detected an unusual shift in recent activity."),
            new("استمرار لفترة", "التنبيه استمر أكثر من 10 دقائق.", "Sustained duration", "Alert persisted for more than 10 minutes.")
        };

        var alert = new RiskAlert
        {
            UserId = userId,
            Source = "EarlyWarningSimulation",
            HeartRateBpm = 128,
            ActivitySummary = "نشاط غير معتاد",
            DurationMinutes = 12,
            ReasonsJson = JsonSerializer.Serialize(reasons, JsonOptions),
            Status = RiskAlertStatus.Active,
            CreatedAtUtc = DateTime.UtcNow
        };

        dbContext.RiskAlerts.Add(alert);
        await dbContext.SaveChangesAsync(cancellationToken);

        var emergencyNumber = configuration["Emergency:Number"] ?? "123";
        return StatusCode(StatusCodes.Status201Created, MapDto(alert, emergencyNumber));
    }

    [HttpPost("{id:guid}/acknowledge")]
    public Task<ActionResult<RiskAlertDto>> Acknowledge(Guid id, CancellationToken cancellationToken) =>
        UpdateStatusAsync(id, RiskAlertStatus.Acknowledged, cancellationToken);

    [HttpPost("{id:guid}/dismiss")]
    public Task<ActionResult<RiskAlertDto>> Dismiss(Guid id, CancellationToken cancellationToken) =>
        UpdateStatusAsync(id, RiskAlertStatus.Dismissed, cancellationToken);

    private async Task<ActionResult<RiskAlertDto>> UpdateStatusAsync(
        Guid id,
        RiskAlertStatus newStatus,
        CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var alert = await dbContext.RiskAlerts
            .FirstOrDefaultAsync(a => a.Id == id && a.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Alert not found.", "alert_not_found");

        alert.Status = newStatus;
        alert.ResolvedAtUtc ??= DateTime.UtcNow;
        await dbContext.SaveChangesAsync(cancellationToken);

        var emergencyNumber = configuration["Emergency:Number"] ?? "123";
        return Ok(MapDto(alert, emergencyNumber));
    }

    private static RiskAlertDto MapDto(RiskAlert alert, string emergencyNumber)
    {
        var reasons = JsonSerializer.Deserialize<List<AlertReasonDto>>(alert.ReasonsJson, JsonOptions) ?? [];
        return new RiskAlertDto(
            alert.Id,
            alert.Source,
            alert.HeartRateBpm,
            alert.ActivitySummary,
            alert.DurationMinutes,
            reasons,
            alert.Status.ToString(),
            MedicalDisclaimers.EarlyWarningAlertAr,
            MedicalDisclaimers.EarlyWarningAlertEn,
            emergencyNumber,
            alert.CreatedAtUtc,
            alert.ResolvedAtUtc);
    }
}
