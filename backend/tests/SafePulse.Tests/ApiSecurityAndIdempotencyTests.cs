using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using SafePulse.Application.Appointments;
using SafePulse.Application.Auth;
using SafePulse.Application.Medications;
using SafePulse.Application.Profile;
using SafePulse.Application.Wellness;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Tests;

public sealed class SafePulseApiFactory : WebApplicationFactory<Program>, IDisposable
{
    private readonly string _dbName = $"SafePulseTestDb_{Guid.NewGuid():N}";
    private readonly string _tempUploads = Path.Combine(Path.GetTempPath(), $"safepulse_tests_{Guid.NewGuid():N}");

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Testing");
        builder.UseSetting("ConnectionStrings:DefaultConnection", "Test-only-unused-placeholder");
        builder.UseSetting(
            "Jwt:SigningKey",
            Convert.ToBase64String(RandomNumberGenerator.GetBytes(48)));
        builder.UseSetting("Jwt:Issuer", "SafePulse.Api");
        builder.UseSetting("Jwt:Audience", "SafePulse.Mobile");
        builder.UseSetting("Storage:RootPath", _tempUploads);
        builder.UseSetting("Features:EnableDemoSimulation", "false");

        builder.ConfigureServices(services =>
        {
            services.RemoveAll<IDbContextOptionsConfiguration<SafePulseDbContext>>();
            services.RemoveAll<DbContextOptions<SafePulseDbContext>>();
            services.AddDbContext<SafePulseDbContext>(options =>
                options.UseInMemoryDatabase(_dbName));

            using var sp = services.BuildServiceProvider();
            using var scope = sp.CreateScope();
            var db = scope.ServiceProvider.GetRequiredService<SafePulseDbContext>();
            db.Database.EnsureCreated();

            if (!db.ChronicConditions.Any())
            {
                db.ChronicConditions.AddRange(
                    new ChronicCondition { Id = 1, Code = "none", NameAr = "لا يوجد", NameEn = "None" },
                    new ChronicCondition { Id = 2, Code = "asthma", NameAr = "ربو", NameEn = "Asthma" },
                    new ChronicCondition { Id = 3, Code = "hypertension", NameAr = "ضغط الدم", NameEn = "Hypertension" });
            }

            if (!db.RehabExercises.Any())
            {
                db.RehabExercises.Add(new RehabExercise
                {
                    Id = 1,
                    Code = "breathing_deep",
                    Category = RehabCategory.Breathing,
                    TitleAr = "تمارين التنفس العميق",
                    TitleEn = "Deep Breathing Exercises",
                    DurationMinutes = 3,
                    RepsOrSetsLabelAr = "3 مجموعات",
                    RepsOrSetsLabelEn = "3 sets",
                    SortOrder = 1
                });
            }

            db.SaveChanges();
        });
    }

    public new void Dispose()
    {
        base.Dispose();
        if (Directory.Exists(_tempUploads))
        {
            Directory.Delete(_tempUploads, recursive: true);
        }
    }
}

public sealed class ApiSecurityAndIdempotencyTests : IClassFixture<SafePulseApiFactory>
{
    private readonly HttpClient _client;

    public ApiSecurityAndIdempotencyTests(SafePulseApiFactory factory)
    {
        _client = factory.CreateClient();
    }

    [Fact]
    public async Task ProtectedEndpoint_WithoutToken_Returns401()
    {
        var response = await _client.GetAsync("/api/v1/profile");
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Health_ReturnsDatabaseStatusWithoutAmbiguousRoute()
    {
        var response = await _client.GetAsync("/api/health");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        using var payload = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal("Healthy", payload.RootElement.GetProperty("status").GetString());
        Assert.Equal("Connected", payload.RootElement.GetProperty("database").GetString());
    }

    [Fact]
    public async Task CrossUserIdorAttempt_Returns404()
    {
        var userA = await RegisterAsync("usera@example.com");
        var userB = await RegisterAsync("userb@example.com");

        using var createReq = new HttpRequestMessage(HttpMethod.Post, "/api/v1/appointments")
        {
            Content = JsonContent.Create(new CreateAppointmentRequest(
                null,
                "مستشفى النيل التخصصي",
                "د. خالد",
                "باطنية",
                DateTime.UtcNow.AddDays(1)))
        };
        createReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", userA.AccessToken);
        var createdResp = await _client.SendAsync(createReq);
        createdResp.EnsureSuccessStatusCode();
        var appt = await createdResp.Content.ReadFromJsonAsync<AppointmentDto>();
        Assert.NotNull(appt);

        using var idorReq = new HttpRequestMessage(HttpMethod.Delete, $"/api/v1/appointments/{appt!.Id}");
        idorReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", userB.AccessToken);
        var idorResp = await _client.SendAsync(idorReq);

        Assert.Equal(HttpStatusCode.NotFound, idorResp.StatusCode);
    }

    [Fact]
    public async Task TakeDose_AndRehabToggle_AreIdempotentForStars()
    {
        var auth = await RegisterAsync($"stars_{Guid.NewGuid():N}@example.com");

        // Create medication -> auto-generates today's dose
        using var medReq = new HttpRequestMessage(HttpMethod.Post, "/api/v1/medications")
        {
            Content = JsonContent.Create(new CreateMedicationRequest("باراسيتامول 500 ملغ", "قرص", new TimeOnly(9, 0), 7, 1))
        };
        medReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        var medResp = await _client.SendAsync(medReq);
        Assert.Equal(HttpStatusCode.Created, medResp.StatusCode);

        using var dosesReq = new HttpRequestMessage(HttpMethod.Get, "/api/v1/doses/today");
        dosesReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        var todayDoses = await (await _client.SendAsync(dosesReq)).Content.ReadFromJsonAsync<TodayDosesResponse>();
        Assert.NotNull(todayDoses);
        var doseId = todayDoses!.Doses.Single().Id;

        // First take -> +1 star
        using var take1Req = new HttpRequestMessage(HttpMethod.Post, $"/api/v1/doses/{doseId}/take");
        take1Req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        var take1 = await (await _client.SendAsync(take1Req)).Content.ReadFromJsonAsync<TakeDoseResponse>();
        Assert.Equal(1, take1!.StarsAwarded);
        Assert.Equal(1, take1.MotivationalStars);

        // Repeat take -> 0 stars awarded
        using var take2Req = new HttpRequestMessage(HttpMethod.Post, $"/api/v1/doses/{doseId}/take");
        take2Req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        var take2 = await (await _client.SendAsync(take2Req)).Content.ReadFromJsonAsync<TakeDoseResponse>();
        Assert.Equal(0, take2!.StarsAwarded);
        Assert.Equal(1, take2.MotivationalStars);

        // Rehab toggle on -> +1 star (total 2)
        using var rehab1Req = new HttpRequestMessage(HttpMethod.Post, "/api/v1/rehab/1/toggle");
        rehab1Req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        var r1 = await (await _client.SendAsync(rehab1Req)).Content.ReadFromJsonAsync<ToggleRehabResponse>();
        Assert.Equal(1, r1!.StarsAwarded);
        Assert.Equal(2, r1.MotivationalStars);

        // Toggle off and back on -> 0 extra stars (still 2)
        using var rehab2Req = new HttpRequestMessage(HttpMethod.Post, "/api/v1/rehab/1/toggle");
        rehab2Req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        await _client.SendAsync(rehab2Req);

        using var rehab3Req = new HttpRequestMessage(HttpMethod.Post, "/api/v1/rehab/1/toggle");
        rehab3Req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        var r3 = await (await _client.SendAsync(rehab3Req)).Content.ReadFromJsonAsync<ToggleRehabResponse>();
        Assert.Equal(0, r3!.StarsAwarded);
        Assert.Equal(2, r3.MotivationalStars);
    }

    [Fact]
    public async Task ChronicConditions_RejectsNoneWithOtherCondition()
    {
        var auth = await RegisterAsync($"cond_{Guid.NewGuid():N}@example.com");

        using var req = new HttpRequestMessage(HttpMethod.Put, "/api/v1/profile/chronic-conditions")
        {
            Content = JsonContent.Create(new UpdateChronicConditionsRequest(["none", "asthma"]))
        };
        req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);

        var resp = await _client.SendAsync(req);
        Assert.Equal(HttpStatusCode.BadRequest, resp.StatusCode);
    }

    [Fact]
    public async Task Register_RejectsNoneCombinedWithCondition()
    {
        var response = await _client.PostAsJsonAsync(
            "/api/v1/auth/register",
            new RegisterRequest(
                "مستخدم اختبار",
                $"invalid_conditions_{Guid.NewGuid():N}@example.com",
                "TestPass!123",
                30,
                "ar",
                ["none", "asthma"]));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Register_RejectsUnknownChronicConditionCode()
    {
        var response = await _client.PostAsJsonAsync(
            "/api/v1/auth/register",
            new RegisterRequest(
                "مستخدم اختبار",
                $"unknown_condition_{Guid.NewGuid():N}@example.com",
                "TestPass!123",
                30,
                "ar",
                ["unknown_condition"]));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task SimulateAlert_OutsideDevAndDisabled_Returns404()
    {
        var auth = await RegisterAsync($"sim_{Guid.NewGuid():N}@example.com");
        using var req = new HttpRequestMessage(HttpMethod.Post, "/api/v1/alerts/simulate");
        req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);

        var resp = await _client.SendAsync(req);
        Assert.Equal(HttpStatusCode.NotFound, resp.StatusCode);
    }

    private async Task<AuthResponse> RegisterAsync(string email)
    {
        var resp = await _client.PostAsJsonAsync("/api/v1/auth/register", new RegisterRequest(
            "مستخدم اختبار",
            email,
            "TestPass!123",
            30,
            "ar"));
        resp.EnsureSuccessStatusCode();
        return (await resp.Content.ReadFromJsonAsync<AuthResponse>())!;
    }
}
