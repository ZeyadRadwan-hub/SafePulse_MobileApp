using System.Globalization;
using FluentValidation;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Api.Extensions;
using SafePulse.Application.Common;
using SafePulse.Application.Medications;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Authorize]
public sealed class MedicationsController(SafePulseDbContext dbContext) : ControllerBase
{
    [HttpGet("api/v1/medications")]
    public async Task<ActionResult<IReadOnlyList<MedicationDto>>> GetMedications(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var items = await dbContext.Medications
            .AsNoTracking()
            .Where(m => m.UserId == userId && m.IsActive)
            .OrderBy(m => m.ScheduledTime)
            .Select(m => MapMedication(m))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }

    [HttpPost("api/v1/medications")]
    public async Task<ActionResult<MedicationDto>> CreateMedication(
        [FromBody] CreateMedicationRequest request,
        [FromServices] IValidator<CreateMedicationRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var userId = User.GetUserId();
        var today = DateOnly.FromDateTime(DateTime.UtcNow);

        var medication = new Medication
        {
            UserId = userId,
            Name = request.Name.Trim(),
            DosageNote = request.DosageNote.Trim(),
            ScheduledTime = request.ScheduledTime,
            DurationDays = request.DurationDays,
            TimesPerDay = request.TimesPerDay,
            IsActive = true,
            StartDate = today,
            EndDate = today.AddDays(request.DurationDays - 1),
            CreatedAtUtc = DateTime.UtcNow
        };

        dbContext.Medications.Add(medication);

        var dailyTimes = AdherenceCalculator.ExpandDailyTimes(medication.ScheduledTime, medication.TimesPerDay);
        foreach (var time in dailyTimes)
        {
            var scheduledForUtc = today.ToDateTime(time, DateTimeKind.Utc);
            dbContext.MedicationDoseLogs.Add(new MedicationDoseLog
            {
                MedicationId = medication.Id,
                UserId = userId,
                ScheduledForUtc = scheduledForUtc,
                Status = DoseStatus.Pending
            });
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        return StatusCode(StatusCodes.Status201Created, MapMedication(medication));
    }

    [HttpPut("api/v1/medications/{id:guid}")]
    public async Task<ActionResult<MedicationDto>> UpdateMedication(
        Guid id,
        [FromBody] UpdateMedicationRequest request,
        [FromServices] IValidator<UpdateMedicationRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var userId = User.GetUserId();

        var medication = await dbContext.Medications
            .FirstOrDefaultAsync(m => m.Id == id && m.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Medication not found.", "medication_not_found");

        medication.Name = request.Name.Trim();
        medication.DosageNote = request.DosageNote.Trim();
        medication.ScheduledTime = request.ScheduledTime;
        medication.DurationDays = request.DurationDays;
        medication.TimesPerDay = request.TimesPerDay;
        medication.IsActive = request.IsActive;
        medication.EndDate = medication.StartDate.AddDays(request.DurationDays - 1);

        if (!medication.IsActive)
        {
            await RemoveFuturePendingDosesAsync(medication.Id, userId, cancellationToken);
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        return Ok(MapMedication(medication));
    }

    [HttpDelete("api/v1/medications/{id:guid}")]
    public async Task<IActionResult> DeleteMedication(Guid id, CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var medication = await dbContext.Medications
            .FirstOrDefaultAsync(m => m.Id == id && m.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Medication not found.", "medication_not_found");

        // Preserve historical Taken logs while clearing pending/snoozed doses from today forward.
        medication.IsActive = false;
        await RemoveFuturePendingDosesAsync(medication.Id, userId, cancellationToken);

        await dbContext.SaveChangesAsync(cancellationToken);
        return NoContent();
    }

    [HttpGet("api/v1/doses/today")]
    public async Task<ActionResult<TodayDosesResponse>> GetTodayDoses(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var todayStart = DateTime.UtcNow.Date;
        var tomorrowStart = todayStart.AddDays(1);

        await EnsureTodayDosesGeneratedAsync(userId, todayStart, tomorrowStart, cancellationToken);

        var logs = await dbContext.MedicationDoseLogs
            .AsNoTracking()
            .Include(d => d.Medication)
            .Where(d => d.UserId == userId
                && d.ScheduledForUtc >= todayStart
                && d.ScheduledForUtc < tomorrowStart
                && (d.Medication.IsActive || d.Status == DoseStatus.Taken))
            .OrderBy(d => d.ScheduledForUtc)
            .ToListAsync(cancellationToken);

        var total = logs.Count;
        var taken = logs.Count(d => d.Status == DoseStatus.Taken);
        var adherence = AdherenceCalculator.ComputePercent(taken, total);

        return Ok(new TodayDosesResponse(adherence, taken, total, logs.Select(MapDose).ToList()));
    }

    [HttpGet("api/v1/doses/weekly-summary")]
    public async Task<ActionResult<IReadOnlyList<DailyAdherencePointDto>>> GetWeeklySummary(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var todayDate = DateOnly.FromDateTime(DateTime.UtcNow);
        var startDateUtc = todayDate.AddDays(-6).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc);
        var endDateUtc = todayDate.AddDays(1).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc);

        var logs = await dbContext.MedicationDoseLogs
            .AsNoTracking()
            .Where(d => d.UserId == userId && d.ScheduledForUtc >= startDateUtc && d.ScheduledForUtc < endDateUtc)
            .ToListAsync(cancellationToken);

        var arCulture = CultureInfo.GetCultureInfo("ar-SA");
        var enCulture = CultureInfo.GetCultureInfo("en-US");

        var points = new List<DailyAdherencePointDto>(7);
        for (int offset = -6; offset <= 0; offset++)
        {
            var date = todayDate.AddDays(offset);
            var dayLogs = logs.Where(l => DateOnly.FromDateTime(l.ScheduledForUtc) == date).ToList();
            var total = dayLogs.Count;
            var taken = dayLogs.Count(l => l.Status == DoseStatus.Taken);
            var dt = date.ToDateTime(TimeOnly.MinValue);

            points.Add(new DailyAdherencePointDto(
                date,
                dt.ToString("dddd", arCulture),
                dt.ToString("ddd", enCulture),
                taken,
                total,
                AdherenceCalculator.ComputePercent(taken, total)));
        }

        return Ok(points);
    }

    [HttpPost("api/v1/doses/{id:guid}/take")]
    public async Task<ActionResult<TakeDoseResponse>> TakeDose(Guid id, CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var dose = await dbContext.MedicationDoseLogs
            .Include(d => d.Medication)
            .FirstOrDefaultAsync(d => d.Id == id && d.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Dose log not found.", "dose_not_found");

        var user = await dbContext.Users.FirstOrDefaultAsync(u => u.Id == userId, cancellationToken)
            ?? throw new NotFoundAppException("User not found.", "user_not_found");

        int starsAwarded = 0;
        if (dose.Status != DoseStatus.Taken)
        {
            dose.Status = DoseStatus.Taken;
            dose.TakenAtUtc = DateTime.UtcNow;
            dose.SnoozedUntilUtc = null;
            user.MotivationalStars += 1;
            user.UpdatedAtUtc = DateTime.UtcNow;
            starsAwarded = 1;
            await dbContext.SaveChangesAsync(cancellationToken);
        }

        var todayStart = DateTime.UtcNow.Date;
        var tomorrowStart = todayStart.AddDays(1);
        var todayLogs = await dbContext.MedicationDoseLogs
            .AsNoTracking()
            .Where(d => d.UserId == userId && d.ScheduledForUtc >= todayStart && d.ScheduledForUtc < tomorrowStart)
            .ToListAsync(cancellationToken);

        var todayAdherence = AdherenceCalculator.ComputePercent(
            todayLogs.Count(d => d.Status == DoseStatus.Taken),
            todayLogs.Count);

        return Ok(new TakeDoseResponse(MapDose(dose), user.MotivationalStars, starsAwarded, todayAdherence));
    }

    [HttpPost("api/v1/doses/{id:guid}/snooze")]
    public async Task<ActionResult<DoseLogDto>> SnoozeDose(
        Guid id,
        [FromBody] SnoozeDoseRequest? request,
        CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var dose = await dbContext.MedicationDoseLogs
            .Include(d => d.Medication)
            .FirstOrDefaultAsync(d => d.Id == id && d.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Dose log not found.", "dose_not_found");

        if (dose.Status == DoseStatus.Taken)
        {
            return Ok(MapDose(dose));
        }

        var minutes = Math.Clamp(request?.Minutes ?? 10, 1, 120);
        dose.Status = DoseStatus.Snoozed;
        dose.SnoozedUntilUtc = DateTime.UtcNow.AddMinutes(minutes);
        await dbContext.SaveChangesAsync(cancellationToken);

        return Ok(MapDose(dose));
    }

    private async Task EnsureTodayDosesGeneratedAsync(
        Guid userId,
        DateTime todayStart,
        DateTime tomorrowStart,
        CancellationToken cancellationToken)
    {
        var today = DateOnly.FromDateTime(todayStart);
        var activeMeds = await dbContext.Medications
            .Where(m => m.UserId == userId && m.IsActive && m.StartDate <= today && m.EndDate >= today)
            .ToListAsync(cancellationToken);

        if (activeMeds.Count == 0)
        {
            return;
        }

        var existingMedIds = await dbContext.MedicationDoseLogs
            .Where(d => d.UserId == userId && d.ScheduledForUtc >= todayStart && d.ScheduledForUtc < tomorrowStart)
            .Select(d => d.MedicationId)
            .Distinct()
            .ToHashSetAsync(cancellationToken);

        var added = false;
        foreach (var med in activeMeds)
        {
            if (existingMedIds.Contains(med.Id))
            {
                continue;
            }

            foreach (var time in AdherenceCalculator.ExpandDailyTimes(med.ScheduledTime, med.TimesPerDay))
            {
                dbContext.MedicationDoseLogs.Add(new MedicationDoseLog
                {
                    MedicationId = med.Id,
                    UserId = userId,
                    ScheduledForUtc = today.ToDateTime(time, DateTimeKind.Utc),
                    Status = DoseStatus.Pending
                });
                added = true;
            }
        }

        if (added)
        {
            await dbContext.SaveChangesAsync(cancellationToken);
        }
    }

    private async Task RemoveFuturePendingDosesAsync(Guid medicationId, Guid userId, CancellationToken cancellationToken)
    {
        var todayStart = DateTime.UtcNow.Date;
        var pendingLogs = await dbContext.MedicationDoseLogs
            .Where(d => d.MedicationId == medicationId
                && d.UserId == userId
                && d.ScheduledForUtc >= todayStart
                && d.Status != DoseStatus.Taken)
            .ToListAsync(cancellationToken);

        if (pendingLogs.Count > 0)
        {
            dbContext.MedicationDoseLogs.RemoveRange(pendingLogs);
        }
    }

    private static MedicationDto MapMedication(Medication m) =>
        new(m.Id, m.Name, m.DosageNote, m.ScheduledTime, m.DurationDays, m.TimesPerDay, m.IsActive, m.StartDate, m.EndDate);

    private static DoseLogDto MapDose(MedicationDoseLog d) =>
        new(
            d.Id,
            d.MedicationId,
            d.Medication.Name,
            d.Medication.DosageNote,
            TimeOnly.FromDateTime(d.ScheduledForUtc),
            d.ScheduledForUtc,
            d.Status.ToString(),
            d.TakenAtUtc,
            d.SnoozedUntilUtc);
}
