using FluentValidation;

namespace SafePulse.Application.Profile;

public sealed class UpdateProfileRequestValidator : AbstractValidator<UpdateProfileRequest>
{
    private static readonly string[] AllowedBloodTypes = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"];

    public UpdateProfileRequestValidator()
    {
        RuleFor(x => x.FullName)
            .NotEmpty()
            .MaximumLength(150);

        RuleFor(x => x.Age)
            .InclusiveBetween(1, 120)
            .When(x => x.Age.HasValue);

        RuleFor(x => x.BloodType)
            .Must(bt => AllowedBloodTypes.Contains(bt!, StringComparer.OrdinalIgnoreCase))
            .When(x => !string.IsNullOrWhiteSpace(x.BloodType))
            .WithMessage("Invalid blood type.");

        RuleFor(x => x.LastDonationDate)
            .MaximumLength(50);
    }
}

public sealed class UpdateLanguageRequestValidator : AbstractValidator<UpdateLanguageRequest>
{
    public UpdateLanguageRequestValidator()
    {
        RuleFor(x => x.PreferredLanguage)
            .Must(l => l is "ar" or "en")
            .WithMessage("PreferredLanguage must be 'ar' or 'en'.");
    }
}

public sealed class UpdateChronicConditionsRequestValidator : AbstractValidator<UpdateChronicConditionsRequest>
{
    public UpdateChronicConditionsRequestValidator()
    {
        RuleFor(x => x.ConditionCodes)
            .NotNull();

        RuleFor(x => x.ConditionCodes)
            .Must(codes =>
            {
                var normalized = codes.Select(c => c.Trim().ToLowerInvariant()).Distinct().ToList();
                return !(normalized.Contains("none") && normalized.Count > 1);
            })
            .WithMessage("Chronic condition 'none' cannot be combined with other conditions.");
    }
}
