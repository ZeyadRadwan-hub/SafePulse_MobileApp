using SafePulse.Application.Facilities;
using SafePulse.Application.Labs;
using SafePulse.Application.Medications;
using SafePulse.Application.Profile;
using SafePulse.Application.Symptoms;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;
using Npgsql;

namespace SafePulse.Tests;

public sealed class DomainLogicTests
{
    [Fact]
    public void Triage_MildHeadache_ReturnsLowRiskWithoutAlert()
    {
        var sut = new DeterministicTriageService();
        var result = sut.Evaluate("صداع خفيف", ["صداع"], "today", SeverityLevel.Mild);

        Assert.Equal(TriageRiskLevel.Low, result.RiskLevel);
        Assert.False(result.ShouldTriggerAlert);
    }

    [Theory]
    [InlineData("أشعر بألم صدر", new[] { "ألم صدر" }, SeverityLevel.Moderate)]
    [InlineData("لدي ضيق تنفس مفاجئ", new[] { "ضيق تنفس" }, SeverityLevel.Mild)]
    [InlineData("ألم شديد بالبطن", new[] { "ألم في البطن" }, SeverityLevel.Severe)]
    public void Triage_RedFlagOrSevere_ReturnsHighRiskAndTriggersAlert(
        string description,
        string[] tags,
        SeverityLevel severity)
    {
        var sut = new DeterministicTriageService();
        var result = sut.Evaluate(description, tags, "today", severity);

        Assert.Equal(TriageRiskLevel.High, result.RiskLevel);
        Assert.True(result.ShouldTriggerAlert);
        Assert.Equal(128, result.EstimatedHeartRateBpm);
    }

    [Fact]
    public void Haversine_OrdersCloserFacilityFirst()
    {
        var originLat = 24.7136;
        var originLng = 46.6753;

        var nearKm = GeoDistanceCalculator.HaversineKm(originLat, originLng, 24.7230, 46.6835);
        var farKm = GeoDistanceCalculator.HaversineKm(originLat, originLng, 24.7410, 46.6650);

        Assert.True(nearKm > 0);
        Assert.True(nearKm < farKm);
    }

    [Theory]
    [InlineData(3, 4, 75)]
    [InlineData(0, 0, 0)]
    [InlineData(4, 4, 100)]
    [InlineData(3, 6, 50)]
    public void AdherenceCalculator_ComputesRoundedPercentage(int taken, int total, int expected)
    {
        Assert.Equal(expected, AdherenceCalculator.ComputePercent(taken, total));
    }

    [Fact]
    public void AdherenceCalculator_ExpandsDailyTimesCorrectly()
    {
        var times = AdherenceCalculator.ExpandDailyTimes(new TimeOnly(8, 0), 3);
        Assert.Equal([new TimeOnly(8, 0), new TimeOnly(16, 0), new TimeOnly(0, 0)], times);
    }

    [Fact]
    public void FileValidation_AcceptsValidMagicBytes_AndRejectsSpoofedFiles()
    {
        var validPdf = "%PDF-1.7\n"u8.ToArray();
        var validJpg = new byte[] { 0xFF, 0xD8, 0xFF, 0xE0 };
        var validPng = new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A };
        var spoofedPdf = "MZ\x90\x00This is not a PDF"u8.ToArray();

        Assert.True(FileValidationHelper.ValidateLabFile("report.pdf", validPdf.Length, validPdf).IsValid);
        Assert.True(FileValidationHelper.ValidateLabFile("scan.jpg", validJpg.Length, validJpg).IsValid);
        Assert.True(FileValidationHelper.ValidateLabFile("scan.png", validPng.Length, validPng).IsValid);

        Assert.False(FileValidationHelper.ValidateLabFile("fake.pdf", spoofedPdf.Length, spoofedPdf).IsValid);
        Assert.False(FileValidationHelper.ValidateLabFile("huge.pdf", FileValidationHelper.MaxUploadBytes + 1, validPdf).IsValid);
        Assert.False(FileValidationHelper.ValidateLabFile("script.exe", 10, validPdf).IsValid);
    }

    [Fact]
    public void ChronicConditionValidator_RejectsNoneCombinedWithOtherConditions()
    {
        var validator = new UpdateChronicConditionsRequestValidator();

        var validNone = validator.Validate(new UpdateChronicConditionsRequest(["none"]));
        var validMulti = validator.Validate(new UpdateChronicConditionsRequest(["asthma", "hypertension"]));
        var invalidMix = validator.Validate(new UpdateChronicConditionsRequest(["none", "asthma"]));

        Assert.True(validNone.IsValid);
        Assert.True(validMulti.IsValid);
        Assert.False(invalidMix.IsValid);
    }

    [Fact]
    public void PostgresConnectionStringParser_ConvertsUriAndDecodesCredentials()
    {
        var connectionString = PostgresConnectionStringParser.Normalize(
            "postgres://safeuser:p%40ss%3Aword@db.example:5433/safepulse?sslmode=require");
        var parsed = new NpgsqlConnectionStringBuilder(connectionString);

        Assert.Equal("db.example", parsed.Host);
        Assert.Equal(5433, parsed.Port);
        Assert.Equal("safepulse", parsed.Database);
        Assert.Equal("safeuser", parsed.Username);
        Assert.Equal("p@ss:word", parsed.Password);
        Assert.Equal(SslMode.Require, parsed.SslMode);
    }

    [Fact]
    public void PostgresConnectionStringParser_PreservesNpgsqlConnectionStrings()
    {
        const string connectionString = "Host=localhost;Database=safepulse;Username=safeuser";

        Assert.Equal(connectionString, PostgresConnectionStringParser.Normalize(connectionString));
    }
}
