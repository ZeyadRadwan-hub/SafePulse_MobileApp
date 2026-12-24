using FluentValidation;

namespace SafePulse.Application.Auth;

public sealed class RegisterRequestValidator : AbstractValidator<RegisterRequest>
{
    public RegisterRequestValidator()
    {
        RuleFor(x => x.FullName)
            .NotEmpty()
            .MaximumLength(150);

        RuleFor(x => x.Email)
            .NotEmpty()
            .EmailAddress()
            .MaximumLength(256);

        RuleFor(x => x.Password)
            .NotEmpty()
            .MinimumLength(8)
            .MaximumLength(128);

        RuleFor(x => x.Age)
            .InclusiveBetween(1, 120)
            .When(x => x.Age.HasValue);

        RuleFor(x => x.PreferredLanguage)
            .Must(lang => lang is "ar" or "en")
            .WithMessage("PreferredLanguage must be 'ar' or 'en'.");

        RuleForEach(x => x.ChronicConditionCodes)
            .NotEmpty()
            .MaximumLength(64);

        RuleFor(x => x.ChronicConditionCodes)
            .Must(codes =>
            {
                if (codes is null)
                {
                    return true;
                }

                var normalized = codes
                    .Where(code => !string.IsNullOrWhiteSpace(code))
                    .Select(code => code.Trim().ToLowerInvariant())
                    .Distinct()
                    .ToList();
                return !normalized.Contains("none") || normalized.Count == 1;
            })
            .WithMessage("Chronic condition 'none' cannot be combined with other conditions.");
    }
}

public sealed class LoginRequestValidator : AbstractValidator<LoginRequest>
{
    public LoginRequestValidator()
    {
        RuleFor(x => x.Email)
            .NotEmpty()
            .EmailAddress();

        RuleFor(x => x.Password)
            .NotEmpty();
    }
}

public sealed class RefreshTokenRequestValidator : AbstractValidator<RefreshTokenRequest>
{
    public RefreshTokenRequestValidator()
    {
        RuleFor(x => x.RefreshToken)
            .NotEmpty()
            .MaximumLength(512);
    }
}

public sealed class LogoutRequestValidator : AbstractValidator<LogoutRequest>
{
    public LogoutRequestValidator()
    {
        RuleFor(x => x.RefreshToken)
            .NotEmpty()
            .MaximumLength(512);
    }
}
