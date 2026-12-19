using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Application.Common;
using SafePulse.Application.Facilities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Route("api/v1/facilities")]
[Authorize]
public sealed class FacilitiesController(SafePulseDbContext dbContext) : ControllerBase
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);
    private const double DefaultLat = 24.7136;
    private const double DefaultLng = 46.6753;

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<FacilityDto>>> GetFacilities(
        [FromQuery] double? lat = null,
        [FromQuery] double? lng = null,
        [FromQuery] string? query = null,
        [FromQuery] string? filter = null,
        [FromQuery] double radiusKm = 50,
        CancellationToken cancellationToken = default)
    {
        if (lat is < -90 or > 90)
        {
            throw new AppException("Latitude must be between -90 and 90.", 400, "invalid_latitude");
        }
        if (lng is < -180 or > 180)
        {
            throw new AppException("Longitude must be between -180 and 180.", 400, "invalid_longitude");
        }
        if (radiusKm <= 0 || radiusKm > 500)
        {
            throw new AppException("radiusKm must be between 1 and 500.", 400, "invalid_radius");
        }

        var originLat = lat ?? DefaultLat;
        var originLng = lng ?? DefaultLng;

        var dbQuery = dbContext.Facilities.AsNoTracking();

        var normalizedFilter = filter?.Trim().ToLowerInvariant();
        dbQuery = normalizedFilter switch
        {
            "hospital" or "hospitals" => dbQuery.Where(f => f.Type == FacilityType.Hospital),
            "clinic" or "clinics" => dbQuery.Where(f => f.Type == FacilityType.Clinic || f.Type == FacilityType.MedicalCenter),
            "open_now" or "opennow" => dbQuery.Where(f => f.IsOpenNow),
            "emergency_24h" or "emergency24h" => dbQuery.Where(f => f.IsEmergency24h),
            _ => dbQuery
        };

        if (!string.IsNullOrWhiteSpace(query))
        {
            var term = query.Trim();
            dbQuery = dbQuery.Where(f =>
                f.NameAr.Contains(term) ||
                f.NameEn.Contains(term) ||
                f.DistrictAr.Contains(term) ||
                f.DistrictEn.Contains(term));
        }

        var entities = await dbQuery.ToListAsync(cancellationToken);

        var results = entities
            .Select(f =>
            {
                var distanceKm = GeoDistanceCalculator.HaversineKm(originLat, originLng, f.Latitude, f.Longitude);
                var driveMinutes = Math.Max(3, (int)Math.Ceiling(distanceKm * 2.5));
                var services = JsonSerializer.Deserialize<List<string>>(f.ServicesJson, JsonOptions) ?? [];

                return new FacilityDto(
                    f.Id,
                    f.NameAr,
                    f.NameEn,
                    f.DistrictAr,
                    f.DistrictEn,
                    f.Type.ToString(),
                    f.Latitude,
                    f.Longitude,
                    f.IsOpenNow,
                    f.IsEmergency24h,
                    f.Rating,
                    f.AvailableBeds,
                    f.WaitTimeMinutes,
                    f.Phone,
                    services,
                    distanceKm,
                    driveMinutes);
            })
            .Where(f => f.DistanceKm <= radiusKm)
            .OrderBy(f => f.DistanceKm)
            .ToList();

        return Ok(results);
    }
}
