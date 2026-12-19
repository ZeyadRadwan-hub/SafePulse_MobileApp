using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafePulse.Api.Extensions;
using SafePulse.Application.Abstractions;
using SafePulse.Application.Common;
using SafePulse.Application.Labs;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;
using SafePulse.Infrastructure.Persistence;

namespace SafePulse.Api.Controllers;

[ApiController]
[Route("api/v1/labs")]
[Authorize]
public sealed class LabsController(
    SafePulseDbContext dbContext,
    IFileStorageService fileStorageService,
    ILabParserService labParserService) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<LabReportSummaryDto>>> GetAll(CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var items = await dbContext.LabReports
            .AsNoTracking()
            .Where(r => r.UserId == userId)
            .OrderByDescending(r => r.UploadedAtUtc)
            .Select(r => new LabReportSummaryDto(
                r.Id,
                r.LabName,
                r.Title,
                r.OriginalFileName,
                r.ContentType,
                r.FileSizeBytes,
                r.Status.ToString(),
                r.Status == LabReportStatus.DemoParsed,
                r.UploadedAtUtc))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<LabReportDetailDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var report = await dbContext.LabReports
            .AsNoTracking()
            .Include(r => r.Metrics)
            .FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Lab report not found.", "lab_report_not_found");

        return Ok(MapDetail(report));
    }

    [HttpPost("upload")]
    [RequestSizeLimit(FileValidationHelper.MaxUploadBytes + 1024 * 64)]
    [Consumes("multipart/form-data")]
    public async Task<ActionResult<LabReportDetailDto>> Upload(
        [FromForm] IFormFile file,
        [FromForm] string? labName,
        [FromForm] string? title,
        CancellationToken cancellationToken)
    {
        if (file is null || file.Length == 0)
        {
            throw new AppException("A lab report file (PDF, JPG, or PNG) is required.", 400, "lab_file_required");
        }

        byte[] headerBuffer = new byte[16];
        string canonicalContentType;
        await using (var readStream = file.OpenReadStream())
        {
            var bytesRead = await readStream.ReadAsync(headerBuffer.AsMemory(0, headerBuffer.Length), cancellationToken);
            var validation = FileValidationHelper.ValidateLabFile(file.FileName, file.Length, headerBuffer.AsSpan(0, bytesRead));
            if (!validation.IsValid)
            {
                throw new AppException(validation.ErrorMessage!, 400, "invalid_lab_file");
            }
            canonicalContentType = validation.CanonicalContentType!;
        }

        var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
        string storageKey;
        await using (var saveStream = file.OpenReadStream())
        {
            storageKey = await fileStorageService.SaveAsync(saveStream, ext, cancellationToken);
        }

        var sanitizedOriginalName = Path.GetFileName(file.FileName);
        if (sanitizedOriginalName.Length > 260)
        {
            sanitizedOriginalName = sanitizedOriginalName[..260];
        }

        var parsed = await labParserService.ParseAsync(sanitizedOriginalName, labName, title, cancellationToken);

        var report = new LabReport
        {
            UserId = User.GetUserId(),
            LabName = parsed.LabName,
            Title = parsed.Title,
            OriginalFileName = sanitizedOriginalName,
            ContentType = canonicalContentType,
            FileSizeBytes = file.Length,
            StorageKey = storageKey,
            Status = parsed.IsDemoParsed ? LabReportStatus.DemoParsed : LabReportStatus.PendingReview,
            UploadedAtUtc = DateTime.UtcNow,
            Metrics = parsed.Metrics.Select(m => new LabMetric
            {
                TestCode = m.TestCode,
                NameAr = m.NameAr,
                ValueText = m.ValueText,
                Unit = m.Unit,
                ReferenceRange = m.ReferenceRange,
                IsAbnormal = m.IsAbnormal
            }).ToList()
        };

        dbContext.LabReports.Add(report);
        await dbContext.SaveChangesAsync(cancellationToken);

        return StatusCode(StatusCodes.Status201Created, MapDetail(report));
    }

    [HttpGet("{id:guid}/file")]
    public async Task<IActionResult> DownloadFile(Guid id, CancellationToken cancellationToken)
    {
        var userId = User.GetUserId();
        var report = await dbContext.LabReports
            .AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId, cancellationToken)
            ?? throw new NotFoundAppException("Lab report not found.", "lab_report_not_found");

        var stream = await fileStorageService.OpenReadAsync(report.StorageKey, cancellationToken);
        if (stream is null)
        {
            throw new NotFoundAppException("Stored lab file is unavailable.", "lab_file_missing");
        }

        Response.Headers.XContentTypeOptions = "nosniff";
        return File(stream, report.ContentType, Path.GetFileName(report.OriginalFileName));
    }

    private static LabReportDetailDto MapDetail(LabReport r) =>
        new(
            r.Id,
            r.LabName,
            r.Title,
            r.OriginalFileName,
            r.ContentType,
            r.FileSizeBytes,
            r.Status.ToString(),
            r.Status == LabReportStatus.DemoParsed,
            r.UploadedAtUtc,
            r.Metrics.Select(m => new LabMetricDto(
                m.Id,
                m.TestCode,
                m.NameAr,
                m.ValueText,
                m.Unit,
                m.ReferenceRange,
                m.IsAbnormal)).ToList());
}
