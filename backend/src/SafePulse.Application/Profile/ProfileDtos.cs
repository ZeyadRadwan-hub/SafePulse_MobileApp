namespace SafePulse.Application.Profile;

public sealed record ChronicConditionDto(string Code, string NameAr, string NameEn);

public sealed record ProfileDto(
    Guid Id,
    string FullName,
    string Email,
    int? Age,
    DateOnly? DateOfBirth,
    string? BloodType,
    string? LastDonationDate,
    string PreferredLanguage,
    string CarePlanTier,
    int MotivationalStars,
    bool OnboardingCompleted,
    IReadOnlyList<ChronicConditionDto> ChronicConditions);

public sealed record UpdateProfileRequest(
    string FullName,
    int? Age,
    DateOnly? DateOfBirth,
    string? BloodType,
    string? LastDonationDate);

public sealed record UpdateLanguageRequest(string PreferredLanguage);

public sealed record UpdateChronicConditionsRequest(IReadOnlyList<string> ConditionCodes);

public sealed record OnboardingCompleteResponse(bool OnboardingCompleted);
