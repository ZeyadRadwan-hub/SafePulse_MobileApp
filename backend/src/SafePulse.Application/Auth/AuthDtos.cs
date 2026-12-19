namespace SafePulse.Application.Auth;

public sealed record RegisterRequest(
    string FullName,
    string Email,
    string Password,
    int? Age,
    string PreferredLanguage = "ar",
    IReadOnlyList<string>? ChronicConditionCodes = null,
    string? DeviceInfo = null);

public sealed record LoginRequest(
    string Email,
    string Password,
    string? DeviceInfo = null);

public sealed record RefreshTokenRequest(
    string RefreshToken,
    string? DeviceInfo = null);

public sealed record LogoutRequest(
    string RefreshToken);

public sealed record AuthUserSummary(
    Guid Id,
    string FullName,
    string Email,
    string PreferredLanguage,
    bool OnboardingCompleted,
    int MotivationalStars);

public sealed record AuthResponse(
    string AccessToken,
    DateTime ExpiresAtUtc,
    string RefreshToken,
    AuthUserSummary User);
