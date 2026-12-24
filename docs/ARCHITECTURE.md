# SafePulse (سيف بلس) — System Architecture & Engineering Blueprint

> **Brand Promise:** `"اطمن على نفسك — نبضك بأمان — صحتك بين يديك"`
> **Status:** Phase 0 Architecture & Contract Specification (Approved baseline before implementation)

---

## 1. Development Environment

| Component | Project target | Notes |
| --- | --- | --- |
| **.NET SDK** | `10.0` | All backend projects target `net10.0` |
| **EF Core CLI** | `dotnet-ef` `10.0.16` | Used for SQL Server Code-First migrations |
| **Flutter SDK** | `3.47.9` stable | Dart `3.13.7` |
| **Databases** | SQL Server or PostgreSQL | Run either in Docker for cross-platform development |
| **Design References** | `Docx/design_refs/` | Presentation and UI reference PDFs |

### SQL Server Connection Strategy
- **Cross-platform Development:** Run SQL Server in Docker and connect with `Server=localhost,1433;Database=SafePulseDb;User Id=sa;...`, or use PostgreSQL in Docker.
- **Secret Management:** Never commit connection strings or JWT signing keys. Configure via `dotnet user-secrets` in `backend/src/SafePulse.Api` (`ConnectionStrings:DefaultConnection`, `Jwt:SigningKey`), with safe placeholders in `appsettings.Development.json`.
- **Migrations:** SQL Server uses checked-in EF migrations. PostgreSQL creates a new schema with `EnsureCreated`; schema evolution requires provider-specific migrations.

### Local API Port & Client Targets
- **Backend HTTP Port:** `5080` (`http://localhost:5080`, API base `/api/v1`)
- **Android Emulator:** `--dart-define=API_BASE_URL=http://10.0.2.2:5080/api/v1`
- **Linux Desktop / iOS Simulator / Web:** `--dart-define=API_BASE_URL=http://localhost:5080/api/v1`
- **Physical Device (LAN):** `--dart-define=API_BASE_URL=http://<LAN_IP>:5080/api/v1`

---

## 2. Monorepo Layout

```text
safepulse/
├── Docx/
│   └── design_refs/                  # Original scanned mobile UI & presentation PDFs
├── docs/
│   ├── ARCHITECTURE.md               # System architecture, security, UX & standardization rules
│   └── API_CONTRACT.md               # REST API contract, DTOs, status codes, payloads
├── backend/
│   ├── SafePulse.sln
│   ├── src/
│   │   ├── SafePulse.Domain/         # Entities, enums, value objects, domain invariants
│   │   ├── SafePulse.Application/    # DTOs, service interfaces, triage rules, validators
│   │   ├── SafePulse.Infrastructure/ # EF Core 10 DbContext, SQL Server migrations, JWT/Argon2/PBKDF2 Auth, Storage, Seeder
│   │   └── SafePulse.Api/            # ASP.NET Core 10 API, OpenAPI, ProblemDetails, Middleware, HealthChecks
│   └── tests/
│       └── SafePulse.Tests/          # Unit tests (triage, adherence, auth/ownership) + API smoke checks
├── mobile/
│   └── safepulse_app/                # Flutter feature-first Clean Architecture (RTL AR default / LTR EN)
├── docker-compose.yml                # Optional SQL Server container setup
└── README.md                         # Setup, migration, seed & run instructions
```

---

## 3. Package Selection Policy

Package versions are **not** hardcoded from memory. During Phases 1–3, packages are added with `dotnet add package` and `flutter pub add` to resolve the latest `net10.0` / Dart `3.13` compatible releases:

- **Backend (`SafePulse.*`):**
  - `Microsoft.EntityFrameworkCore.SqlServer` & `Microsoft.EntityFrameworkCore.Design`
  - `Microsoft.AspNetCore.Authentication.JwtBearer`
  - `Microsoft.AspNetCore.OpenApi` (built-in .NET 10 OpenAPI)
  - `FluentValidation` & `FluentValidation.DependencyInjectionExtensions`
  - `Microsoft.Extensions.Diagnostics.HealthChecks.EntityFrameworkCore`
  - Test project: `xunit`, `Microsoft.AspNetCore.Mvc.Testing`, `Microsoft.EntityFrameworkCore.InMemory` (or Sqlite/LocalDB integration fixture)
- **Mobile (`safepulse_app`):**
  - `flutter_riverpod`, `go_router`, `dio`
  - `flutter_secure_storage`, `shared_preferences`
  - `flutter_localizations` (SDK), `intl`
  - `google_fonts` (Cairo + Plus Jakarta Sans, with bundled fallback configuration if offline)
  - `flutter_svg`, `fl_chart`
  - `image_picker`, `file_picker`
  - `flutter_local_notifications`, `timezone`
  - `url_launcher`, `geolocator` (with graceful permission fallback)

---

## 4. Clean Architecture & Real vs. Stubbed Capabilities

### Fully Real (Production-Oriented)
1. **Authentication & Session Management:** User registration/login, salted password hashing (`ASP.NET Core Identity PasswordHasher<User>` using PBKDF2-HMAC-SHA256/SHA512), short-lived JWT access tokens + rotated hashed `RefreshTokens` in SQL Server, `POST /auth/logout` revocation.
2. **Persistence & Migrations:** SQL Server uses EF Core 10 Code-First migrations; PostgreSQL currently creates a fresh schema with `EnsureCreated` and needs provider-specific migrations for future schema changes. The chronic-condition registration catalog is seeded for every provider. Demo facilities, rehab content, and demo-user data are seeded only when `Features:EnableDemoSimulation=true`.
3. **Deterministic Non-Diagnostic Triage Engine:** Rule-based clinical safety triage in `SafePulse.Application` evaluating Arabic/English symptom tags (`ألم صدر` / chest pain, `ضيق تنفس` / shortness of breath), severity (`Severe`), and duration to classify risk (`Low` / `Moderate` / `High`), recommend a specialty, and automatically create a `RiskAlert` when high-risk criteria match.
4. **Geospatial Facility Discovery:** Haversine distance calculation in `SafePulse.Application` / SQL-backed `Facilities` sorted by proximity with open-now, 24h emergency, and type filters. Production requires a verified facility dataset; demo rows are not seeded by the production Blueprint.
5. **Medication Adherence & Motivational Stars:** Server-side dose logging (`Pending` / `Taken` / `Snoozed` / `Skipped`), 7-day adherence aggregation, and authoritative server-side `+1` Motivational Star awards on dose completion and first-time daily rehab completion.
6. **File Upload & Authenticated Streaming:** Lab reports (`PDF`, `JPG`, `PNG` ≤ 10 MB) and symptom voice clips validated by extension, size, and binary magic bytes; stored outside `wwwroot` under a configurable local storage root behind `IFileStorageService`; served only through authenticated ownership-checked streaming endpoints.
7. **Local Device Notifications:** `flutter_local_notifications` scheduling medication reminders and 10-minute snoozes locally on the device.

### Provider-Stubbed Behind Clean Interfaces (Explicitly Marked)
1. **`ILabParserService` → `DemoMockLabParserService`:** Instead of claiming live OCR/AI extraction, uploaded lab files are processed through `ILabParserService`, whose current implementation returns realistic structured sample metrics (`مختبر النخبة الطبي` — Hb, WBC, PLT `250 × 10³/µL` [Ref `150–400`], Glucose, Cholesterol) and explicitly tags the report status as `DemoParsed` (`"DemoParsed"` badge in UI).
2. **`IPushNotificationService` → `LoggingPushNotificationService`:** Clean interface for remote push (FCM/APNs) that logs dispatch intent in development without pretending remote cloud push delivery is active.
3. **Simulated Early-Warning Trigger (`POST /api/v1/alerts/simulate`):** Restricted to `app.Environment.IsDevelopment()` (or explicit demo flag) to generate the `128 BPM` alert experience when no wearable hardware stream is paired.

---

## 5. Security, Privacy & Medical Safety Invariants

- **Per-User Ownership (Anti-IDOR):** Every user-owned query and mutation filters by `UserId == currentUser.Id` extracted strictly from the validated JWT `sub` claim. Accessing another user's ID returns `404 Not Found` or `403 Forbidden`.
- **File Upload Hardening:**
  - Max `10 MB` for lab reports (`PDF`: `%PDF-`, `JPG`: `FF D8 FF`, `PNG`: `89 50 4E 47 0D 0A 1A 0A`).
  - Max `10 MB` for symptom voice attachments (`M4A`/`MP4`, `WAV`, `OGG`, `MP3`/`AAC` magic-byte checks).
  - Randomized GUID storage keys; original filenames sanitized and never used in filesystem paths.
  - Stored in `App_Data/uploads/` outside web root; `X-Content-Type-Options: nosniff` on download.
- **No Sensitive Health Logging:** Global exception handling (`ProblemDetails`, RFC 7807) and HTTP logging redact request bodies, symptom text, lab values, tokens, and passwords.
- **Non-Negotiable Medical Disclaimers:**
  - Symptom Checker & Profile: `"هذه الأداة للاسترشاد فقط ولا تغني عن استشارة الطبيب. إذا كانت حالتك طارئة اتصل بالإسعاف فوراً."`
  - Early-Warning Alert (`128 BPM`): `"التطبيق ده مش دكتور • ده بس تنبيه وهنت • تنبيه مبكر من بياناتك مش تشخيص طبي."` + direct ambulance dial CTA (`tel:123`, configurable).

---

## 6. Design Reference Reconciliation & UX Standardization

1. **5 Persistent Bottom Navigation Tabs (reconciling 6 inconsistent bars in scans):**
   - `الرئيسية` (Home)
   - `الأعراض` (Symptoms)
   - `الخريطة` (Map)
   - `جدولي` (Schedule — segmented sub-tabs: `المواعيد`, `الأدوية والالتزام`, `الروتين والوجبات`, `التأهيل والتمارين`)
   - `حسابي` (Profile)
2. **Unified 5-Slide Onboarding Carousel (`1/5` → `5/5`):**
   - `1/5` أخبر طبيبك بأعراضك
   - `2/5` اعثر على أقرب مستشفى إليك
   - `3/5` المواعيد وتنبيهات تلقائية
   - `4/5` روتين صحي — طعام صحي ورياضة
   - `5/5` ملفي الصحي — بياناتك ونتائج تحاليلك (`HbA1c 5.6%`)
3. **Scan Typo & Artifact Fixes:**
   - `ظهاحاً` → `ظهراً`
   - `أمبيلوديبين` → `أملوديبين 5 ملغ`
   - Al-Nokhba platelet scan artifact (`400-400` / missing value) → `250 × 10³/µL` (Reference: `150–400`)
4. **Presentation Features Integrated:**
   - Accessibility for all 4 personas (elderly, chronic patients, people living alone, low health literacy): ≥ `44×44` px touch targets, WCAG AA contrast, large tabular KPIs, warm reassuring Arabic microcopy, RTL/LTR toggle.
   - Routine targets: `8 أكواب ماء يومياً`, `10,000 خطوة يومياً`, `"حافظ على أدويتك في مكان بارد وجاف"`, and **نجوم تحفيزية (Motivational Stars)**.

### Visual Design Tokens
- **Background Gradient:** `#04101C` → `#082032`
- **Glass Card Surface:** `#0E2538` with border `rgba(46, 230, 168, 0.16)`
- **Primary Accent (Mint/Emerald):** `#2EE6A8` → `#1BD1A5`
- **Secondary Accent (Aqua/Cyan):** `#22D3EE`
- **Semantic Colors:** Healthy `#22C55E`, Caution `#F59E0B`, Critical `#FF4D5E`
- **Typography:** `Cairo` (Arabic) + `Plus Jakarta Sans` (English/numerals with `fontFeatures: [FontFeature.tabularFigures()]`)
- **Logo:** Custom vector `CustomPainter` / SVG **Glowing Shield + Heart + ECG Pulse Line**.

---

## 7. Database Schema Overview (SQL Server and PostgreSQL)

All timestamps are stored in UTC (`DateTime` / `DateTimeOffset`). Normalized tables:
1. `Users` (`Id`, `FullName`, `Email` unique, `PasswordHash`, `Age`, `DateOfBirth`, `BloodType`, `LastDonationDate`, `PreferredLanguage`, `CarePlanTier`, `MotivationalStars`, `OnboardingCompleted`, `CreatedAtUtc`, `UpdatedAtUtc`)
2. `RefreshTokens` (`Id`, `UserId` FK, `TokenHash` unique index, `ExpiresAtUtc`, `RevokedAtUtc`, `DeviceInfo`, `CreatedAtUtc`)
3. `ChronicConditions` (`Id`, `Code` unique, `NameAr`, `NameEn`) & `UserChronicConditions` (`UserId`, `ChronicConditionId`, composite PK)
4. `SymptomLogs` (`Id`, `UserId` FK, `Description` max 500, `AudioStorageKey`, `SelectedTagsJson`, `DurationCode`, `SeverityLevel`, `TriageRiskLevel`, `RecommendedSpecialtyAr`, `RecommendedSpecialtyEn`, `TriggeredAlertId` FK?, `CreatedAtUtc`)
5. `RiskAlerts` (`Id`, `UserId` FK, `Source`, `HeartRateBpm`, `ActivitySummary`, `DurationMinutes`, `ReasonsJson`, `Status`, `CreatedAtUtc`, `ResolvedAtUtc`)
6. `Facilities` (`Id`, `NameAr`, `NameEn`, `DistrictAr`, `DistrictEn`, `Type`, `Latitude`, `Longitude`, `IsOpenNow`, `IsEmergency24h`, `Rating`, `AvailableBeds`, `WaitTimeMinutes`, `Phone`, `ServicesJson`)
7. `Medications` (`Id`, `UserId` FK, `Name`, `DosageNote`, `ScheduledTime`, `DurationDays`, `TimesPerDay`, `IsActive`, `StartDate`, `EndDate`)
8. `MedicationDoseLogs` (`Id`, `MedicationId` FK, `UserId` FK, `ScheduledForUtc`, `Status`, `TakenAtUtc`, `SnoozedUntilUtc`) — indexed on `(UserId, ScheduledForUtc)`
9. `Appointments` (`Id`, `UserId` FK, `FacilityId` FK?, `PlaceName`, `DoctorName?`, `Specialty?`, `ScheduledAtUtc`, `ReminderMinutesBefore=30`, `Status`, `Notes?`)
10. `LabReports` (`Id`, `UserId` FK, `LabName`, `Title`, `OriginalFileName`, `ContentType`, `FileSizeBytes`, `StorageKey`, `Status`, `UploadedAtUtc`) & `LabMetrics` (`Id`, `LabReportId` FK, `TestCode`, `NameAr`, `ValueText`, `Unit`, `ReferenceRange`, `IsAbnormal`)
11. `DailyRoutines` (`Id`, `UserId` FK, `Date`, `WaterCups`, `WaterTarget=8`, `StepsCount`, `StepsTarget=10000`, `ActiveMinutes`, `ActiveTarget=30`, `SleepHours`, `ReminderEnabled`) — unique index on `(UserId, Date)`
12. `MealLogs` (`Id`, `UserId` FK, `Date`, `MealType`, `TitleAr`, `IngredientsAr`, `ScheduledTime`, `Calories`, `ProteinGrams`, `FiberGrams`, `IsCompleted`)
13. `RehabExercises` (`Id`, `Code`, `Category`, `TitleAr`, `TitleEn`, `DurationMinutes`, `RepsOrSetsLabelAr`, `RepsOrSetsLabelEn`, `SortOrder`) & `UserExerciseLogs` (`Id`, `UserId` FK, `ExerciseId` FK, `Date`, `IsCompleted`, `CompletedAtUtc`) — unique index on `(UserId, ExerciseId, Date)`

### Optional Demo Seed (`Features:EnableDemoSimulation=true`)
- **Email:** `ahmed.mohamed@email.com` (password documented only in `README.md` for local dev testing; never used in production)
- **Profile:** Age `32`, DOB `1993-03-12`, Blood `O+`, Last Donation `يناير 2025`, Conditions (`ربو`, `السكري - نوع 2`, `ضغط الدم`), `12` Motivational Stars, `OnboardingCompleted = true`
- **Medications & Today's Adherence (`75%`):** `أملوديبين 5 ملغ` (08:00 - Taken), `فيتامين D3` (14:00 - Taken), `أوميغا 3` (14:00 - Taken), `حديد` (20:00 - Pending)
- **Appointments (2):** `د. خالد العمري` (طب باطني), `د. سارة الحربي` (طب القلب)
- **Lab Reports (4):** `CBC`, `سكر صائم`, `كوليسترول`, `HbA1c 5.6%`
- **Routine / Meals / Rehab:** `5/8` water cups, `6420/10000` steps, `20/30` active minutes; 3 balanced daily meals (`320 / 450 / 350 kcal`); 6 rehab exercises with 3 completed (`50%`).
- **Fresh Registrations:** Receive clean empty states (`"لسه ما سجلتش أي أعراض"`, `"لا توجد مواعيد قادمة حالياً"`). The chronic-condition catalog is available without demo mode; `RehabExercises` and `Facilities` are populated only by the optional demo seed and must be replaced with verified production content before those features are used.
