using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using SafePulse.Application.Common;

namespace SafePulse.Api.Extensions;

public static class ClaimsPrincipalExtensions
{
    public static Guid GetUserId(this ClaimsPrincipal principal)
    {
        var rawId = principal.FindFirstValue(JwtRegisteredClaimNames.Sub)
            ?? principal.FindFirstValue(ClaimTypes.NameIdentifier);

        if (!Guid.TryParse(rawId, out var userId))
        {
            throw new UnauthorizedAppException("Authenticated user identity is missing or invalid.", "invalid_user_claim");
        }

        return userId;
    }
}
