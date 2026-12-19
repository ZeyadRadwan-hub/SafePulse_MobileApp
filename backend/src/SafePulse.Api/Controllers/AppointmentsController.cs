using FluentValidation;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Api.Extensions;
using SafePulse.Application.Appointments;
using SafePulse.Application.Common;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Route("api/v1/appointments")]
[Authorize]
public sealed class AppointmentsController(SafePulseDbContext dbContext) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<AppointmentDto>>> GetAll(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var items = await dbContext.Appointments
            .AsNoTracking()
            .Where(a => a.UserId == userId)
            .OrderBy(a => a.ScheduledAtUtc)
            .Select(a => MapDto(a))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }

    [HttpPost]
    public async Task<ActionResult<AppointmentDto>> Create(
        [FromBody] CreateAppointmentRequest request,
        [FromServices] IValidator<CreateAppointmentRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);

        if (request.FacilityId.HasValue)
        {
            var facilityExists = await dbContext.Facilities.AnyAsync(f => f.Id == request.FacilityId.Value, cancellationToken);
            if (!facilityExists)
            {
                throw new AppException("Selected facility does not exist.", 400, "invalid_facility");
            }
        }

        var entity = new Appointment
        {
            UserId = User.GetUserId(),
            FacilityId = request.FacilityId,
            PlaceName = request.PlaceName.Trim(),
            DoctorName = string.IsNullOrWhiteSpace(request.DoctorName) ? null : request.DoctorName.Trim(),
            Specialty = string.IsNullOrWhiteSpace(request.Specialty) ? null : request.Specialty.Trim(),
            ScheduledAtUtc = DateTime.SpecifyKind(request.ScheduledAtUtc, DateTimeKind.Utc),
            ReminderMinutesBefore = request.ReminderMinutesBefore,
            Status = AppointmentStatus.Upcoming,
            Notes = string.IsNullOrWhiteSpace(request.Notes) ? null : request.Notes.Trim(),
            CreatedAtUtc = DateTime.UtcNow
        };

        dbContext.Appointments.Add(entity);
        await dbContext.SaveChangesAsync(cancellationToken);

        return StatusCode(StatusCodes.Status201Created, MapDto(entity));
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<AppointmentDto>> Update(
        Guid id,
        [FromBody] UpdateAppointmentRequest request,
        [FromServices] IValidator<UpdateAppointmentRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var userId = User.GetUserId();

        var entity = await dbContext.Appointments
            .FirstOrDefaultAsync(a => a.Id == id && a.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Appointment not found.", "appointment_not_found");

        if (request.FacilityId.HasValue)
        {
            var facilityExists = await dbContext.Facilities.AnyAsync(f => f.Id == request.FacilityId.Value, cancellationToken);
            if (!facilityExists)
            {
                throw new AppException("Selected facility does not exist.", 400, "invalid_facility");
            }
        }

        entity.FacilityId = request.FacilityId;
        entity.PlaceName = request.PlaceName.Trim();
        entity.DoctorName = string.IsNullOrWhiteSpace(request.DoctorName) ? null : request.DoctorName.Trim();
        entity.Specialty = string.IsNullOrWhiteSpace(request.Specialty) ? null : request.Specialty.Trim();
        entity.ScheduledAtUtc = DateTime.SpecifyKind(request.ScheduledAtUtc, DateTimeKind.Utc);
        entity.ReminderMinutesBefore = request.ReminderMinutesBefore;
        entity.Status = Enum.Parse<AppointmentStatus>(request.Status, ignoreCase: true);
        entity.Notes = string.IsNullOrWhiteSpace(request.Notes) ? null : request.Notes.Trim();

        await dbContext.SaveChangesAsync(cancellationToken);
        return Ok(MapDto(entity));
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id, CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var entity = await dbContext.Appointments
            .FirstOrDefaultAsync(a => a.Id == id && a.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Appointment not found.", "appointment_not_found");

        dbContext.Appointments.Remove(entity);
        await dbContext.SaveChangesAsync(cancellationToken);
        return NoContent();
    }

    private static AppointmentDto MapDto(Appointment a) =>
        new(
            a.Id,
            a.FacilityId,
            a.PlaceName,
            a.DoctorName,
            a.Specialty,
            a.ScheduledAtUtc,
            a.ReminderMinutesBefore,
            a.Status.ToString(),
            a.Notes);
}
