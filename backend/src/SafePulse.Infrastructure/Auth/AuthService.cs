using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using SafePulse.Application.Abstractions;
using SafePulse.Application.Auth;
using SafePulse.Application.Common;
using SafePulse.Domain.Entities;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Infrastructure.Auth;

public sealed class AuthService(
    SafePulseDbContext dbContext,
    IPasswordHasher<User> passwordHasher,
    IJwtTokenGenerator jwtTokenGenerator,
    IOptions<JwtOptions> jwtOptions) : IAuthService
{
    private readonly JwtOptions _jwtOptions = jwtOptions.Value;

    public async Task<AuthResponse> RegisterAsync(RegisterRequest request, CancellationToken cancellationToken = default)
    {
        var normalizedEmail = request.Email.Trim().ToLowerInvariant();
        var exists = await dbContext.Users.AnyAsync(u => u.Email == normalizedEmail, cancellationToken);
        if (exists)
        {
            throw new ConflictException("An account with this email already exists.", "email_already_exists");
        }

        var user = new User
        {
            FullName = request.FullName.Trim(),
            Email = normalizedEmail,
            Age = request.Age,
            PreferredLanguage = request.PreferredLanguage == "en" ? "en" : "ar",
            CarePlanTier = "خطة الرعاية الأساسية",
            MotivationalStars = 0,
            OnboardingCompleted = false,
            CreatedAtUtc = DateTime.UtcNow,
            UpdatedAtUtc = DateTime.UtcNow
        };
        user.PasswordHash = passwordHasher.HashPassword(user, request.Password);

        if (request.ChronicConditionCodes is { Count: > 0 })
        {
            var codes = request.ChronicConditionCodes
                .Select(c => c.Trim().ToLowerInvariant())
                .Distinct()
                .ToList();

            var conditions = await dbContext.ChronicConditions
                .Where(c => codes.Contains(c.Code))
                .ToListAsync(cancellationToken);

            if (conditions.Count != codes.Count)
            {
                throw new AppException(
                    "One or more chronic condition codes are invalid.",
                    400,
                    "invalid_condition_code");
            }

            foreach (var condition in conditions)
            {
                user.ChronicConditions.Add(new UserChronicCondition
                {
                    UserId = user.Id,
                    ChronicConditionId = condition.Id
                });
            }
        }

        dbContext.Users.Add(user);
        var response = await IssueTokensAsync(user, request.DeviceInfo, cancellationToken);
        await dbContext.SaveChangesAsync(cancellationToken);

        return response;
    }

    public async Task<AuthResponse> LoginAsync(LoginRequest request, CancellationToken cancellationToken = default)
    {
        var normalizedEmail = request.Email.Trim().ToLowerInvariant();
        var user = await dbContext.Users
            .FirstOrDefaultAsync(u => u.Email == normalizedEmail, cancellationToken);

        if (user is null)
        {
            throw new UnauthorizedAppException("Invalid email or password.", "invalid_credentials");
        }

        var verification = passwordHasher.VerifyHashedPassword(user, user.PasswordHash, request.Password);
        if (verification == PasswordVerificationResult.Failed)
        {
            throw new UnauthorizedAppException("Invalid email or password.", "invalid_credentials");
        }

        if (verification == PasswordVerificationResult.SuccessRehashNeeded)
        {
            user.PasswordHash = passwordHasher.HashPassword(user, request.Password);
            user.UpdatedAtUtc = DateTime.UtcNow;
        }

        var response = await IssueTokensAsync(user, request.DeviceInfo, cancellationToken);
        await dbContext.SaveChangesAsync(cancellationToken);

        return response;
    }

    public async Task<AuthResponse> RefreshAsync(RefreshTokenRequest request, CancellationToken cancellationToken = default)
    {
        var tokenHash = jwtTokenGenerator.HashRefreshToken(request.RefreshToken);
        var existingToken = await dbContext.RefreshTokens
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.TokenHash == tokenHash, cancellationToken);

        if (existingToken is null || !existingToken.IsActive)
        {
            // Reuse detection: if an already-revoked token is replayed, revoke all active tokens for that user.
            if (existingToken is not null && existingToken.RevokedAtUtc is not null)
            {
                var activeTokens = await dbContext.RefreshTokens
                    .Where(t => t.UserId == existingToken.UserId && t.RevokedAtUtc == null)
                    .ToListAsync(cancellationToken);
                foreach (var token in activeTokens)
                {
                    token.RevokedAtUtc = DateTime.UtcNow;
                }
                await dbContext.SaveChangesAsync(cancellationToken);
            }

            throw new UnauthorizedAppException("Refresh token is invalid or expired.", "invalid_refresh_token");
        }

        existingToken.RevokedAtUtc = DateTime.UtcNow;
        var response = await IssueTokensAsync(existingToken.User, request.DeviceInfo ?? existingToken.DeviceInfo, cancellationToken);
        await dbContext.SaveChangesAsync(cancellationToken);

        return response;
    }

    public async Task LogoutAsync(Guid userId, LogoutRequest request, CancellationToken cancellationToken = default)
    {
        var tokenHash = jwtTokenGenerator.HashRefreshToken(request.RefreshToken);
        var token = await dbContext.RefreshTokens
            .FirstOrDefaultAsync(t => t.UserId == userId && t.TokenHash == tokenHash, cancellationToken);

        if (token is not null && token.RevokedAtUtc is null)
        {
            token.RevokedAtUtc = DateTime.UtcNow;
            await dbContext.SaveChangesAsync(cancellationToken);
        }
    }

    private Task<AuthResponse> IssueTokensAsync(User user, string? deviceInfo, CancellationToken cancellationToken)
    {
        var (accessToken, expiresAtUtc) = jwtTokenGenerator.GenerateAccessToken(user);
        var rawRefreshToken = jwtTokenGenerator.GenerateRefreshToken();
        var refreshTokenHash = jwtTokenGenerator.HashRefreshToken(rawRefreshToken);

        var refreshEntity = new RefreshToken
        {
            UserId = user.Id,
            TokenHash = refreshTokenHash,
            ExpiresAtUtc = DateTime.UtcNow.AddDays(_jwtOptions.RefreshTokenDays),
            DeviceInfo = string.IsNullOrWhiteSpace(deviceInfo) ? null : deviceInfo.Trim()[..Math.Min(deviceInfo.Trim().Length, 200)],
            CreatedAtUtc = DateTime.UtcNow
        };

        dbContext.RefreshTokens.Add(refreshEntity);

        var summary = new AuthUserSummary(
            user.Id,
            user.FullName,
            user.Email,
            user.PreferredLanguage,
            user.OnboardingCompleted,
            user.MotivationalStars);

        return Task.FromResult(new AuthResponse(accessToken, expiresAtUtc, rawRefreshToken, summary));
    }
}
