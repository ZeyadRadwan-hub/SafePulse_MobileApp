using FluentValidation;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Api.Extensions;
using SafePulse.Application.Common;
using SafePulse.Application.Profile;
using SafePulse.Domain.Entities;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Route("api/v1/profile")]
[Authorize]
public sealed class ProfileController(SafePulseDbContext dbContext) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<ProfileDto>> GetProfile(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var user = await LoadProfileUserAsync(userId, cancellationToken)
            ?? throw new NotFoundAppException("User profile was not found.", "profile_not_found");

        return Ok(MapProfile(user));
    }

    [HttpPut]
    public async Task<ActionResult<ProfileDto>> UpdateProfile(
        [FromBody] UpdateProfileRequest request,
        [FromServices] IValidator<UpdateProfileRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var userId = User.GetUserId();

        var user = await LoadProfileUserAsync(userId, cancellationToken)
            ?? throw new NotFoundAppException("User profile was not found.", "profile_not_found");

        user.FullName = request.FullName.Trim();
        user.Age = request.Age;
        user.DateOfBirth = request.DateOfBirth;
        user.BloodType = string.IsNullOrWhiteSpace(request.BloodType) ? null : request.BloodType.Trim().ToUpperInvariant();
        user.LastDonationDate = string.IsNullOrWhiteSpace(request.LastDonationDate) ? null : request.LastDonationDate.Trim();
        user.UpdatedAtUtc = DateTime.UtcNow;

        await dbContext.SaveChangesAsync(cancellationToken);
        return Ok(MapProfile(user));
    }

    [HttpPut("language")]
    public async Task<ActionResult<ProfileDto>> UpdateLanguage(
        [FromBody] UpdateLanguageRequest request,
        [FromServices] IValidator<UpdateLanguageRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var userId = User.GetUserId();

        var user = await LoadProfileUserAsync(userId, cancellationToken)
            ?? throw new NotFoundAppException("User profile was not found.", "profile_not_found");

        user.PreferredLanguage = request.PreferredLanguage;
        user.UpdatedAtUtc = DateTime.UtcNow;
        await dbContext.SaveChangesAsync(cancellationToken);

        return Ok(MapProfile(user));
    }

    [HttpGet("chronic-conditions/catalog")]
    [AllowAnonymous]
    public async Task<ActionResult<IReadOnlyList<ChronicConditionDto>>> GetConditionCatalog(CancellationToken cancellationToken)
    {
        var items = await dbContext.ChronicConditions
            .OrderBy(c => c.Id)
            .Select(c => new ChronicConditionDto(c.Code, c.NameAr, c.NameEn))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }

    [HttpPut("chronic-conditions")]
    public async Task<ActionResult<ProfileDto>> UpdateChronicConditions(
        [FromBody] UpdateChronicConditionsRequest request,
        [FromServices] IValidator<UpdateChronicConditionsRequest> validator,
        CancellationToken cancellationToken)
    {
        await validator.ValidateAndThrowAsync(request, cancellationToken);
        var userId = User.GetUserId();

        var user = await LoadProfileUserAsync(userId, cancellationToken)
            ?? throw new NotFoundAppException("User profile was not found.", "profile_not_found");

        var requestedCodes = request.ConditionCodes
            .Select(c => c.Trim().ToLowerInvariant())
            .Where(c => !string.IsNullOrWhiteSpace(c))
            .Distinct()
            .ToList();

        var matchingConditions = await dbContext.ChronicConditions
            .Where(c => requestedCodes.Contains(c.Code))
            .ToListAsync(cancellationToken);

        if (matchingConditions.Count != requestedCodes.Count)
        {
            throw new AppException("One or more chronic condition codes are invalid.", 400, "invalid_condition_code");
        }

        dbContext.UserChronicConditions.RemoveRange(user.ChronicConditions);
        foreach (var condition in matchingConditions)
        {
            user.ChronicConditions.Add(new UserChronicCondition
            {
                UserId = user.Id,
                ChronicConditionId = condition.Id
            });
        }

        user.UpdatedAtUtc = DateTime.UtcNow;
        await dbContext.SaveChangesAsync(cancellationToken);

        var reloaded = await LoadProfileUserAsync(userId, cancellationToken)!;
        return Ok(MapProfile(reloaded!));
    }

    [HttpPost("onboarding/complete")]
    public async Task<ActionResult<OnboardingCompleteResponse>> CompleteOnboarding(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var user = await dbContext.Users.FirstOrDefaultAsync(u => u.Id == userId, cancellationToken)
            ?? throw new NotFoundAppException("User profile was not found.", "profile_not_found");

        user.OnboardingCompleted = true;
        user.UpdatedAtUtc = DateTime.UtcNow;
        await dbContext.SaveChangesAsync(cancellationToken);

        return Ok(new OnboardingCompleteResponse(true));
    }

    private Task<User?> LoadProfileUserAsync(Guid userId, CancellationToken cancellationToken) =>
        dbContext.Users
            .Include(u => u.ChronicConditions)
                .ThenInclude(uc => uc.ChronicCondition)
            .FirstOrDefaultAsync(u => u.Id == userId, cancellationToken);

    private static ProfileDto MapProfile(User user) =>
        new(
            user.Id,
            user.FullName,
            user.Email,
            user.Age,
            user.DateOfBirth,
            user.BloodType,
            user.LastDonationDate,
            user.PreferredLanguage,
            user.CarePlanTier,
            user.MotivationalStars,
            user.OnboardingCompleted,
            user.ChronicConditions
                .OrderBy(uc => uc.ChronicConditionId)
                .Select(uc => new ChronicConditionDto(
                    uc.ChronicCondition.Code,
                    uc.ChronicCondition.NameAr,
                    uc.ChronicCondition.NameEn))
                .ToList());
}
