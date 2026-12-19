using FluentValidation;

namespace SafePulse.Application.Appointments;

public sealed record AppointmentDto(
    Guid Id,
    Guid? FacilityId,
    string PlaceName,
    string? DoctorName,
    string? Specialty,
    DateTime ScheduledAtUtc,
    int ReminderMinutesBefore,
    string Status,
    string? Notes);

public sealed record CreateAppointmentRequest(
    Guid? FacilityId,
    string PlaceName,
    string? DoctorName,
    string? Specialty,
    DateTime ScheduledAtUtc,
    int ReminderMinutesBefore = 30,
    string? Notes = null);

public sealed record UpdateAppointmentRequest(
    Guid? FacilityId,
    string PlaceName,
    string? DoctorName,
    string? Specialty,
    DateTime ScheduledAtUtc,
    int ReminderMinutesBefore,
    string Status,
    string? Notes);

public sealed class CreateAppointmentRequestValidator : AbstractValidator<CreateAppointmentRequest>
{
    public CreateAppointmentRequestValidator()
    {
        RuleFor(x => x.PlaceName).NotEmpty().MaximumLength(200);
        RuleFor(x => x.DoctorName).MaximumLength(150);
        RuleFor(x => x.Specialty).MaximumLength(120);
        RuleFor(x => x.ReminderMinutesBefore).InclusiveBetween(5, 1440);
        RuleFor(x => x.Notes).MaximumLength(500);
    }
}

public sealed class UpdateAppointmentRequestValidator : AbstractValidator<UpdateAppointmentRequest>
{
    public UpdateAppointmentRequestValidator()
    {
        RuleFor(x => x.PlaceName).NotEmpty().MaximumLength(200);
        RuleFor(x => x.DoctorName).MaximumLength(150);
        RuleFor(x => x.Specialty).MaximumLength(120);
        RuleFor(x => x.ReminderMinutesBefore).InclusiveBetween(5, 1440);
        RuleFor(x => x.Notes).MaximumLength(500);
        RuleFor(x => x.Status)
            .Must(s => s is "Upcoming" or "Completed" or "Cancelled")
            .WithMessage("Status must be Upcoming, Completed, or Cancelled.");
    }
}
