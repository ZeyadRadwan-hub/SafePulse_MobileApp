using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using SafePulse.Domain.Entities;
using SafePulse.Domain.Enums;

namespace SafePulse.Infrastructure.Persistence;

public sealed class DevDataSeeder(
    SafePulseDbContext dbContext,
    IPasswordHasher<User> passwordHasher,
    IConfiguration configuration,
    ILogger<DevDataSeeder> logger)
{
    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        await SeedRehabExercisesAsync(cancellationToken);
        await SeedFacilitiesAsync(cancellationToken);
        await SeedDemoUserAsync(cancellationToken);
    }

    public Task SeedRegistrationCatalogAsync(CancellationToken cancellationToken = default) =>
        SeedChronicConditionsAsync(cancellationToken);

    private async Task SeedChronicConditionsAsync(CancellationToken cancellationToken)
    {
        var catalog = new (string Code, string NameAr, string NameEn)[]
        {
            ("none", "لا يوجد", "None"),
            ("diabetes_t2", "السكري - نوع 2", "Type 2 Diabetes"),
            ("hypertension", "ضغط الدم", "Hypertension"),
            ("asthma", "ربو", "Asthma"),
            ("heart_disease", "أمراض القلب", "Heart Disease"),
            ("kidney_disease", "أمراض الكلى", "Kidney Disease"),
            ("other", "أخرى", "Other")
        };

        var existingCodes = await dbContext.ChronicConditions
            .Select(c => c.Code)
            .ToHashSetAsync(cancellationToken);

        foreach (var (code, nameAr, nameEn) in catalog)
        {
            if (!existingCodes.Contains(code))
            {
                dbContext.ChronicConditions.Add(new ChronicCondition
                {
                    Code = code,
                    NameAr = nameAr,
                    NameEn = nameEn
                });
            }
        }

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    private async Task SeedRehabExercisesAsync(CancellationToken cancellationToken)
    {
        var catalog = new RehabExercise[]
        {
            new() { Code = "breathing_deep", Category = RehabCategory.Breathing, TitleAr = "تمارين التنفس العميق", TitleEn = "Deep Breathing Exercises", DurationMinutes = 3, RepsOrSetsLabelAr = "3 مجموعات", RepsOrSetsLabelEn = "3 sets", SortOrder = 1 },
            new() { Code = "stretching_light", Category = RehabCategory.Flexibility, TitleAr = "تمارين التمدد الخفيف", TitleEn = "Light Stretching Exercises", DurationMinutes = 5, RepsOrSetsLabelAr = "10 تكرارات", RepsOrSetsLabelEn = "10 reps", SortOrder = 2 },
            new() { Code = "strength_muscle", Category = RehabCategory.Strength, TitleAr = "تمارين تقوية العضلات", TitleEn = "Muscle Strengthening Exercises", DurationMinutes = 10, RepsOrSetsLabelAr = "12 تكرار", RepsOrSetsLabelEn = "12 reps", SortOrder = 3 },
            new() { Code = "walking_regular", Category = RehabCategory.Walking, TitleAr = "المشي المنتظم", TitleEn = "Regular Walking", DurationMinutes = 15, RepsOrSetsLabelAr = "سرعة معتدلة", RepsOrSetsLabelEn = "Moderate pace", SortOrder = 4 },
            new() { Code = "balance_training", Category = RehabCategory.Flexibility, TitleAr = "تمارين التوازن", TitleEn = "Balance Exercises", DurationMinutes = 7, RepsOrSetsLabelAr = "8 تكرارات", RepsOrSetsLabelEn = "8 reps", SortOrder = 5 },
            new() { Code = "neck_shoulder_relax", Category = RehabCategory.Flexibility, TitleAr = "تمارين استرخاء الكتف والرقبة", TitleEn = "Shoulder & Neck Relaxation", DurationMinutes = 5, RepsOrSetsLabelAr = "6 تكرارات", RepsOrSetsLabelEn = "6 reps", SortOrder = 6 }
        };

        var existingCodes = await dbContext.RehabExercises
            .Select(e => e.Code)
            .ToHashSetAsync(cancellationToken);

        foreach (var ex in catalog)
        {
            if (!existingCodes.Contains(ex.Code))
            {
                dbContext.RehabExercises.Add(ex);
            }
        }

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    private async Task SeedFacilitiesAsync(CancellationToken cancellationToken)
    {
        if (await dbContext.Facilities.AnyAsync(cancellationToken))
        {
            return;
        }

        dbContext.Facilities.AddRange(
            new Facility
            {
                NameAr = "مستشفى الملك فهد التخصصي",
                NameEn = "King Fahad Specialist Hospital",
                DistrictAr = "حي الروضة",
                DistrictEn = "Al Rawdah",
                Type = FacilityType.Hospital,
                Latitude = 24.7230,
                Longitude = 46.6835,
                IsOpenNow = true,
                IsEmergency24h = true,
                Rating = 4.8m,
                AvailableBeds = 18,
                WaitTimeMinutes = 10,
                Phone = "920001234",
                ServicesJson = "[\"طوارئ\",\"مختبر\",\"قلب\"]"
            },
            new Facility
            {
                NameAr = "مستشفى د. سليمان الحبيب",
                NameEn = "Dr. Sulaiman Al Habib Hospital",
                DistrictAr = "حي العليا",
                DistrictEn = "Al Olaya",
                Type = FacilityType.Hospital,
                Latitude = 24.6960,
                Longitude = 46.6860,
                IsOpenNow = true,
                IsEmergency24h = true,
                Rating = 4.7m,
                AvailableBeds = 12,
                WaitTimeMinutes = 15,
                Phone = "920004567",
                ServicesJson = "[\"عيادات\",\"صيدلية\",\"طوارئ\"]"
            },
            new Facility
            {
                NameAr = "مجمع إيماني الطبي",
                NameEn = "Imani Medical Complex",
                DistrictAr = "حي النرجس",
                DistrictEn = "Al Narjis",
                Type = FacilityType.MedicalCenter,
                Latitude = 24.7065,
                Longitude = 46.6520,
                IsOpenNow = true,
                IsEmergency24h = false,
                Rating = 4.5m,
                AvailableBeds = 6,
                WaitTimeMinutes = 15,
                Phone = "920007890",
                ServicesJson = "[\"عيادات\",\"مختبر\"]"
            },
            new Facility
            {
                NameAr = "مستشفى النيل التخصصي",
                NameEn = "Nile Specialist Hospital",
                DistrictAr = "وسط المدينة",
                DistrictEn = "Downtown",
                Type = FacilityType.Hospital,
                Latitude = 24.7410,
                Longitude = 46.6650,
                IsOpenNow = true,
                IsEmergency24h = true,
                Rating = 4.6m,
                AvailableBeds = 9,
                WaitTimeMinutes = 20,
                Phone = "920009999",
                ServicesJson = "[\"طوارئ\",\"باطنية\",\"مختبر\"]"
            });

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    private async Task SeedDemoUserAsync(CancellationToken cancellationToken)
    {
        const string demoEmail = "ahmed.mohamed@email.com";
        var existingDemoUser = await dbContext.Users
            .SingleOrDefaultAsync(u => u.Email == demoEmail, cancellationToken);
        if (existingDemoUser != null)
        {
            existingDemoUser.MotivationalStars = 12;
            existingDemoUser.OnboardingCompleted = true;
            await NormalizeDemoDailyStateAsync(existingDemoUser, cancellationToken);
            await dbContext.SaveChangesAsync(cancellationToken);
            return;
        }

        var demoPassword = configuration["DemoSeed:Password"];
        if (string.IsNullOrWhiteSpace(demoPassword))
        {
            logger.LogWarning("DemoSeed:Password is not configured in user-secrets/configuration; skipping demo user creation.");
            return;
        }

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var todayUtc = DateTime.UtcNow.Date;

        var demoUser = new User
        {
            FullName = "أحمد محمد",
            Email = demoEmail,
            Age = 32,
            DateOfBirth = new DateOnly(1993, 3, 12),
            BloodType = "O+",
            LastDonationDate = "يناير 2025",
            PreferredLanguage = "ar",
            CarePlanTier = "خطة الرعاية الأساسية",
            MotivationalStars = 12,
            OnboardingCompleted = true,
            CreatedAtUtc = DateTime.UtcNow,
            UpdatedAtUtc = DateTime.UtcNow
        };
        demoUser.PasswordHash = passwordHasher.HashPassword(demoUser, demoPassword);

        var conditionIds = await dbContext.ChronicConditions
            .Where(c => c.Code == "asthma" || c.Code == "diabetes_t2" || c.Code == "hypertension")
            .Select(c => c.Id)
            .ToListAsync(cancellationToken);

        foreach (var condId in conditionIds)
        {
            demoUser.ChronicConditions.Add(new UserChronicCondition
            {
                UserId = demoUser.Id,
                ChronicConditionId = condId
            });
        }

        dbContext.Users.Add(demoUser);
        await dbContext.SaveChangesAsync(cancellationToken);

        // Medications & today's dose logs (75% adherence: 3/4 taken) + 6 prior days for weekly chart
        var medAmlodipine = new Medication
        {
            UserId = demoUser.Id,
            Name = "أملوديبين 5 ملغ",
            DosageNote = "قرص واحد بعد الإفطار",
            ScheduledTime = new TimeOnly(8, 0),
            DurationDays = 30,
            TimesPerDay = 1,
            IsActive = true,
            StartDate = today.AddDays(-7),
            EndDate = today.AddDays(23)
        };
        var medVitaminD = new Medication
        {
            UserId = demoUser.Id,
            Name = "فيتامين D3",
            DosageNote = "كبسولة واحدة ظهراً",
            ScheduledTime = new TimeOnly(14, 0),
            DurationDays = 30,
            TimesPerDay = 1,
            IsActive = true,
            StartDate = today.AddDays(-7),
            EndDate = today.AddDays(23)
        };
        var medOmega3 = new Medication
        {
            UserId = demoUser.Id,
            Name = "أوميغا 3",
            DosageNote = "كبسولة واحدة مع الغداء",
            ScheduledTime = new TimeOnly(14, 0),
            DurationDays = 30,
            TimesPerDay = 1,
            IsActive = true,
            StartDate = today.AddDays(-7),
            EndDate = today.AddDays(23)
        };
        var medIron = new Medication
        {
            UserId = demoUser.Id,
            Name = "حديد",
            DosageNote = "قرص واحد قبل العشاء",
            ScheduledTime = new TimeOnly(20, 0),
            DurationDays = 30,
            TimesPerDay = 1,
            IsActive = true,
            StartDate = today.AddDays(-7),
            EndDate = today.AddDays(23)
        };
        dbContext.Medications.AddRange(medAmlodipine, medVitaminD, medOmega3, medIron);
        await dbContext.SaveChangesAsync(cancellationToken);

        var meds = new[] { medAmlodipine, medVitaminD, medOmega3, medIron };
        var doseLogs = new List<MedicationDoseLog>
        {
            new() { MedicationId = medAmlodipine.Id, UserId = demoUser.Id, ScheduledForUtc = todayUtc.AddHours(8), Status = DoseStatus.Taken, TakenAtUtc = todayUtc.AddHours(8).AddMinutes(5) },
            new() { MedicationId = medVitaminD.Id, UserId = demoUser.Id, ScheduledForUtc = todayUtc.AddHours(14), Status = DoseStatus.Taken, TakenAtUtc = todayUtc.AddHours(14).AddMinutes(3) },
            new() { MedicationId = medOmega3.Id, UserId = demoUser.Id, ScheduledForUtc = todayUtc.AddHours(14), Status = DoseStatus.Taken, TakenAtUtc = todayUtc.AddHours(14).AddMinutes(4) },
            new() { MedicationId = medIron.Id, UserId = demoUser.Id, ScheduledForUtc = todayUtc.AddHours(20), Status = DoseStatus.Pending }
        };

        // Historical 6 days for 7-day adherence chart
        var priorTakenCounts = new[] { 4, 3, 4, 2, 3, 4 };
        for (int daysAgo = 1; daysAgo <= 6; daysAgo++)
        {
            var dayUtc = todayUtc.AddDays(-daysAgo);
            var takenTarget = priorTakenCounts[daysAgo - 1];
            for (int i = 0; i < meds.Length; i++)
            {
                var med = meds[i];
                var scheduled = dayUtc.AddHours(med.ScheduledTime.Hour).AddMinutes(med.ScheduledTime.Minute);
                var isTaken = i < takenTarget;
                doseLogs.Add(new MedicationDoseLog
                {
                    MedicationId = med.Id,
                    UserId = demoUser.Id,
                    ScheduledForUtc = scheduled,
                    Status = isTaken ? DoseStatus.Taken : DoseStatus.Skipped,
                    TakenAtUtc = isTaken ? scheduled.AddMinutes(5) : null
                });
            }
        }
        dbContext.MedicationDoseLogs.AddRange(doseLogs);

        // Appointments (2)
        var kingFahad = await dbContext.Facilities.FirstOrDefaultAsync(f => f.NameEn == "King Fahad Specialist Hospital", cancellationToken);
        var sulaimanHabib = await dbContext.Facilities.FirstOrDefaultAsync(f => f.NameEn == "Dr. Sulaiman Al Habib Hospital", cancellationToken);

        dbContext.Appointments.AddRange(
            new Appointment
            {
                UserId = demoUser.Id,
                FacilityId = kingFahad?.Id,
                PlaceName = kingFahad?.NameAr ?? "مستشفى الملك فهد التخصصي",
                DoctorName = "د. خالد العمري",
                Specialty = "استشارة - طب باطني",
                ScheduledAtUtc = todayUtc.AddDays(2).AddHours(10).AddMinutes(30),
                ReminderMinutesBefore = 30,
                Status = AppointmentStatus.Upcoming
            },
            new Appointment
            {
                UserId = demoUser.Id,
                FacilityId = sulaimanHabib?.Id,
                PlaceName = sulaimanHabib?.NameAr ?? "مستشفى د. سليمان الحبيب",
                DoctorName = "د. سارة الحربي",
                Specialty = "استشارة - طب القلب",
                ScheduledAtUtc = todayUtc.AddDays(6).AddHours(13),
                ReminderMinutesBefore = 30,
                Status = AppointmentStatus.Upcoming
            });

        // Lab reports (4)
        var cbcReport = new LabReport
        {
            UserId = demoUser.Id,
            LabName = "مختبر ألفا",
            Title = "صورة دم كاملة CBC",
            OriginalFileName = "cbc_2025_05.pdf",
            ContentType = "application/pdf",
            FileSizeBytes = 245_000,
            StorageKey = "seed-cbc-demo",
            Status = LabReportStatus.Normal,
            UploadedAtUtc = DateTime.UtcNow.AddDays(-30),
            Metrics =
            [
                new LabMetric { TestCode = "HB", NameAr = "الهيموغلوبين Hb", ValueText = "14.2", Unit = "g/dL", ReferenceRange = "13.5 - 17.5", IsAbnormal = false },
                new LabMetric { TestCode = "WBC", NameAr = "كريات الدم WBC", ValueText = "6.8", Unit = "10³/µL", ReferenceRange = "4.0 - 11.0", IsAbnormal = false },
                new LabMetric { TestCode = "PLT", NameAr = "الصفائح PLT", ValueText = "250", Unit = "10³/µL", ReferenceRange = "150 - 400", IsAbnormal = false }
            ]
        };
        var glucoseReport = new LabReport
        {
            UserId = demoUser.Id,
            LabName = "مختبر ألفا",
            Title = "سكر صائم",
            OriginalFileName = "glucose_2025_04.pdf",
            ContentType = "application/pdf",
            FileSizeBytes = 180_000,
            StorageKey = "seed-glucose-demo",
            Status = LabReportStatus.Normal,
            UploadedAtUtc = DateTime.UtcNow.AddDays(-45),
            Metrics =
            [
                new LabMetric { TestCode = "GLU", NameAr = "جلوكوز صائم Glucose", ValueText = "92", Unit = "mg/dL", ReferenceRange = "70 - 99", IsAbnormal = false }
            ]
        };
        var lipidReport = new LabReport
        {
            UserId = demoUser.Id,
            LabName = "مختبر النيل",
            Title = "كوليسترول",
            OriginalFileName = "cholesterol_2025_03.pdf",
            ContentType = "application/pdf",
            FileSizeBytes = 210_000,
            StorageKey = "seed-lipid-demo",
            Status = LabReportStatus.PendingReview,
            UploadedAtUtc = DateTime.UtcNow.AddDays(-90),
            Metrics =
            [
                new LabMetric { TestCode = "CHOL", NameAr = "كوليسترول Cholesterol", ValueText = "178", Unit = "mg/dL", ReferenceRange = "< 200", IsAbnormal = false }
            ]
        };
        var hba1cReport = new LabReport
        {
            UserId = demoUser.Id,
            LabName = "مختبر النخبة الطبي",
            Title = "السكر التراكمي HbA1c",
            OriginalFileName = "hba1c_2025_05.pdf",
            ContentType = "application/pdf",
            FileSizeBytes = 195_000,
            StorageKey = "seed-hba1c-demo",
            Status = LabReportStatus.Normal,
            UploadedAtUtc = DateTime.UtcNow.AddDays(-15),
            Metrics =
            [
                new LabMetric { TestCode = "HBA1C", NameAr = "السكر التراكمي HbA1c", ValueText = "5.6", Unit = "%", ReferenceRange = "< 5.7", IsAbnormal = false }
            ]
        };
        dbContext.LabReports.AddRange(cbcReport, glucoseReport, lipidReport, hba1cReport);

        // Daily Routine (today: 5/8 cups, 6420/10000 steps, 20/30 active minutes)
        dbContext.DailyRoutines.Add(new DailyRoutine
        {
            UserId = demoUser.Id,
            Date = today,
            WaterCups = 5,
            WaterTarget = 8,
            StepsCount = 6420,
            StepsTarget = 10000,
            ActiveMinutes = 20,
            ActiveTarget = 30,
            SleepHours = 7.5m,
            ReminderEnabled = true
        });

        // Meal Logs (3 balanced daily meals)
        dbContext.MealLogs.AddRange(
            new MealLog
            {
                UserId = demoUser.Id,
                Date = today,
                MealType = MealType.Breakfast,
                TitleAr = "شوفان بالحليب مع بيض مسلوق",
                IngredientsAr = "شوفان، حليب خالي الدسم، موز، بيضتين مسلوقتين وخضار",
                ScheduledTime = new TimeOnly(7, 30),
                Calories = 320,
                ProteinGrams = 18,
                FiberGrams = 6,
                IsCompleted = true
            },
            new MealLog
            {
                UserId = demoUser.Id,
                Date = today,
                MealType = MealType.Lunch,
                TitleAr = "صدر دجاج مشوي مع أرز بني",
                IngredientsAr = "صدر دجاج مشوي، أرز بني، سلطة خضراء وزيت زيتون",
                ScheduledTime = new TimeOnly(13, 0),
                Calories = 450,
                ProteinGrams = 35,
                FiberGrams = 5,
                IsCompleted = true
            },
            new MealLog
            {
                UserId = demoUser.Id,
                Date = today,
                MealType = MealType.Dinner,
                TitleAr = "شوربة عدس مع سمك سلمون",
                IngredientsAr = "شوربة عدس خفيفة، قطعة سلمون وسبانخ بالثوم",
                ScheduledTime = new TimeOnly(20, 0),
                Calories = 350,
                ProteinGrams = 28,
                FiberGrams = 7,
                IsCompleted = false
            });

        // Rehab exercises: 3 of 6 completed (50%)
        var firstThreeExercises = await dbContext.RehabExercises
            .OrderBy(e => e.SortOrder)
            .Take(3)
            .ToListAsync(cancellationToken);

        foreach (var ex in firstThreeExercises)
        {
            dbContext.UserExerciseLogs.Add(new UserExerciseLog
            {
                UserId = demoUser.Id,
                ExerciseId = ex.Id,
                Date = today,
                IsCompleted = true,
                StarAwarded = true,
                CompletedAtUtc = DateTime.UtcNow.AddHours(-2)
            });
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        logger.LogInformation("Development demo data seeded successfully for SafePulse.");
    }

    private async Task NormalizeDemoDailyStateAsync(User demoUser, CancellationToken cancellationToken)
    {
        var today = DateTime.UtcNow.Date;
        var todayDoseLogs = await dbContext.MedicationDoseLogs
            .Where(log => log.UserId == demoUser.Id && log.ScheduledForUtc.Date == today)
            .OrderBy(log => log.ScheduledForUtc)
            .ToListAsync(cancellationToken);

        for (var index = 0; index < todayDoseLogs.Count; index++)
        {
            var log = todayDoseLogs[index];
            if (index < 3)
            {
                log.Status = DoseStatus.Taken;
                log.TakenAtUtc ??= log.ScheduledForUtc.AddMinutes(5);
            }
            else
            {
                log.Status = DoseStatus.Pending;
                log.TakenAtUtc = null;
            }
        }

        var todayDate = DateOnly.FromDateTime(today);
        var firstThreeExercises = await dbContext.RehabExercises
            .OrderBy(exercise => exercise.SortOrder)
            .Take(3)
            .ToListAsync(cancellationToken);

        foreach (var exercise in firstThreeExercises)
        {
            var existing = await dbContext.UserExerciseLogs
                .SingleOrDefaultAsync(
                    log => log.UserId == demoUser.Id &&
                           log.ExerciseId == exercise.Id &&
                           log.Date == todayDate,
                    cancellationToken);

            if (existing == null)
            {
                dbContext.UserExerciseLogs.Add(new UserExerciseLog
                {
                    UserId = demoUser.Id,
                    ExerciseId = exercise.Id,
                    Date = todayDate,
                    IsCompleted = true,
                    StarAwarded = true,
                    CompletedAtUtc = DateTime.UtcNow
                });
            }
            else
            {
                existing.IsCompleted = true;
            }
        }
    }
}
