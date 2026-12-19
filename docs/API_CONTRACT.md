# SafePulse (سيف بلس) — REST API Contract (`/api/v1`)

- **Base URL (Dev):** `http://localhost:5080/api/v1`
- **Health Check:** `GET /api/health` (unauthenticated; returns DB connectivity status)
- **OpenAPI Spec (Dev):** `GET /openapi/v1.json`
- **Auth Scheme:** `Authorization: Bearer <accessToken>` (JWT HS256, 15–30 min expiry) + rotating opaque refresh tokens (`POST /auth/refresh`).
- **Error Format:** RFC 7807 `application/problem+json` (`type`, `title`, `status`, `detail`, `errors` for validation).

---

## 1. Health

### `GET /api/health`
- **200 OK** (or **503 Service Unavailable** if SQL Server is unreachable)
```json
{
  "status": "Healthy",
  "database": "Connected",
  "utcTimestamp": "2026-12-18T17:00:00Z"
}
```

---

## 2. Authentication (`/api/v1/auth`)

### `POST /api/v1/auth/register`
- **Body:**
```json
{
  "fullName": "أحمد محمد علي",
  "email": "user@example.com",
  "password": "<choose-a-strong-password>",
  "age": 32,
  "preferredLanguage": "ar",
  "chronicConditionCodes": ["diabetes_t2", "hypertension"]
}
```
- **201 Created:**
```json
{
  "accessToken": "<jwt>",
  "expiresAtUtc": "2026-12-18T17:30:00Z",
  "refreshToken": "<opaque-token>",
  "user": {
    "id": "b1f2c3d4-...",
    "fullName": "أحمد محمد علي",
    "email": "user@example.com",
    "preferredLanguage": "ar",
    "onboardingCompleted": false,
    "motivationalStars": 0
  }
}
```
- **409 Conflict:** Email already registered (`ProblemDetails`).
- **400 Bad Request:** Validation errors.

### `POST /api/v1/auth/login`
- **Body:** `{ "email": "...", "password": "...", "deviceInfo": "Flutter Android" }`
- **200 OK:** Same `AuthResponseDto` as register.
- **401 Unauthorized:** Invalid credentials.

### `POST /api/v1/auth/refresh`
- **Body:** `{ "refreshToken": "<opaque-token>", "deviceInfo": "Flutter Android" }`
- **200 OK:** Rotated `AuthResponseDto` (previous refresh token revoked).
- **401 Unauthorized:** Invalid, expired, or revoked refresh token.

### `POST /api/v1/auth/logout` *(Authenticated)*
- **Body:** `{ "refreshToken": "<opaque-token>" }`
- **204 No Content**

---

## 3. Profile & Onboarding (`/api/v1/profile`) *(Authenticated)*

### `GET /api/v1/profile`
- **200 OK:**
```json
{
  "id": "b1f2c3d4-...",
  "fullName": "أحمد محمد",
  "email": "ahmed.mohamed@email.com",
  "age": 32,
  "dateOfBirth": "1993-03-12",
  "bloodType": "O+",
  "lastDonationDate": "يناير 2025",
  "preferredLanguage": "ar",
  "carePlanTier": "خطة الرعاية الأساسية",
  "motivationalStars": 12,
  "onboardingCompleted": true,
  "chronicConditions": [
    { "code": "asthma", "nameAr": "ربو", "nameEn": "Asthma" },
    { "code": "diabetes_t2", "nameAr": "السكري - نوع 2", "nameEn": "Type 2 Diabetes" },
    { "code": "hypertension", "nameAr": "ضغط الدم", "nameEn": "Hypertension" }
  ]
}
```

### `PUT /api/v1/profile`
- **Body:** `{ "fullName": "...", "age": 32, "dateOfBirth": "1993-03-12", "bloodType": "O+", "lastDonationDate": "يناير 2025" }`
- **200 OK:** Updated `ProfileDto`.

### `PUT /api/v1/profile/language`
- **Body:** `{ "preferredLanguage": "ar" }` (`"ar"` | `"en"`)
- **200 OK:** Updated `ProfileDto`.

### `PUT /api/v1/profile/chronic-conditions`
- **Body:** `{ "conditionCodes": ["asthma", "hypertension"] }` (also supports `GET /api/v1/profile/chronic-conditions/catalog` for lookup list)
- **200 OK:** Updated `ProfileDto`.

### `POST /api/v1/profile/onboarding/complete`
- **200 OK:** `{ "onboardingCompleted": true }`

---

## 4. Symptoms & Non-Diagnostic Triage (`/api/v1/symptoms`) *(Authenticated)*

### `GET /api/v1/symptoms`
- **200 OK:** Array of `SymptomLogDto` ordered newest first (`[]` for new users).

### `POST /api/v1/symptoms`
- **Body:**
```json
{
  "description": "أشعر بصداع منذ يومين مع دوخة خفيفة",
  "selectedTags": ["صداع", "دوخة"],
  "durationCode": "2_3_days",
  "severityLevel": "Moderate"
}
```
- **Deterministic Triage Output (`201 Created`):**
  - High-risk tags (`ألم صدر`, `ضيق تنفس`, `chest_pain`, `shortness_of_breath`) or `severityLevel == "Severe"` with cardiac/respiratory keywords trigger `triageRiskLevel: "High"` and create an active `RiskAlert` (`triggeredAlertId` populated).
```json
{
  "id": "...",
  "description": "أشعر بصداع منذ يومين مع دوخة خفيفة",
  "selectedTags": ["صداع", "دوخة"],
  "durationCode": "2_3_days",
  "severityLevel": "Moderate",
  "triageRiskLevel": "Moderate",
  "recommendedSpecialtyAr": "طب باطني / أعصاب",
  "recommendedSpecialtyEn": "Internal Medicine / Neurology",
  "guidanceMessageAr": "يُنصح بحجز استشارة طبية للمتابعة. هذه الأداة للاسترشاد فقط ولا تغني عن استشارة الطبيب.",
  "guidanceMessageEn": "Consider scheduling a medical consultation. This tool is for guidance only and does not replace a doctor.",
  "triggeredAlertId": null,
  "hasAudio": false,
  "createdAtUtc": "2026-12-18T17:05:00Z"
}
```

### `POST /api/v1/symptoms/voice` *(Multipart Form)*
- **Form Fields:** `audio` (`m4a`/`wav`/`ogg`/`mp3` ≤ 10 MB, magic-byte validated), optional `description`, `selectedTags`, `durationCode`, `severityLevel`.
- **201 Created:** `SymptomLogDto` with `hasAudio: true`.

---

## 5. Early-Warning Risk Alerts (`/api/v1/alerts`) *(Authenticated)*

### `GET /api/v1/alerts?status=Active`
- **200 OK:** List of `RiskAlertDto` ordered newest first.
```json
[
  {
    "id": "...",
    "source": "EarlyWarningSimulation",
    "heartRateBpm": 128,
    "activitySummary": "نشاط غير معتاد",
    "durationMinutes": 12,
    "reasons": [
      { "titleAr": "نبض القلب مرتفع", "detailAr": "تم تسجيل نبض أعلى من المعتاد لفترة." },
      { "titleAr": "نشاط غير معتاد", "detailAr": "لاحظنا تغيير في نشاطك الأخير." },
      { "titleAr": "استمرار لفترة", "detailAr": "التنبيه استمر أكثر من 10 دقائق." }
    ],
    "status": "Active",
    "disclaimerAr": "التطبيق ده مش دكتور • ده بس تنبيه وهنت • تنبيه مبكر من بياناتك مش تشخيص طبي.",
    "createdAtUtc": "2026-12-18T17:10:00Z",
    "resolvedAtUtc": null
  }
]
```

### `POST /api/v1/alerts/simulate` *(Development / Demo Mode Only)*
- **201 Created:** Generates a `128 BPM` `RiskAlertDto` for demonstrating the full-screen early-warning alert flow. Returns `404` when simulation is disabled in production.

### `POST /api/v1/alerts/{id}/acknowledge`
### `POST /api/v1/alerts/{id}/dismiss`
- **200 OK:** Updated `RiskAlertDto` (`Status`: `Acknowledged` / `Dismissed`, `ResolvedAtUtc` set).
- **404 Not Found:** If alert does not exist or belongs to another user.

---

## 6. Nearby Facilities & Map (`/api/v1/facilities`) *(Authenticated)*

### `GET /api/v1/facilities?lat=24.7136&lng=46.6753&query=&filter=nearest&radiusKm=25`
- **Filters:** `nearest` (default), `hospital`, `clinic`, `emergency24h`, `openNow`
- **200 OK:** Facilities sorted by Haversine distance (`distanceKm`, `estimatedDriveMinutes`), including `availableBeds`, `waitTimeMinutes`, `rating`, `phone`, `services`.

---

## 7. Medications & Adherence (`/api/v1/medications` & `/api/v1/doses`) *(Authenticated)*

### `GET /api/v1/medications`
### `POST /api/v1/medications`
- **Body:** `{ "name": "باراسيتامول 500 ملغ", "dosageNote": "قرص واحد بعد الأكل", "scheduledTime": "09:00", "durationDays": 7, "timesPerDay": 2 }`
- **201 Created:** Creates medication + auto-generates today's `MedicationDoseLogs`.
### `PUT /api/v1/medications/{id}`
### `DELETE /api/v1/medications/{id}`

### `GET /api/v1/doses/today`
- **200 OK:**
```json
{
  "adherencePercent": 75,
  "takenCount": 3,
  "totalCount": 4,
  "doses": [
    {
      "id": "...",
      "medicationId": "...",
      "medicationName": "أملوديبين 5 ملغ",
      "dosageNote": "قرص واحد بعد الإفطار",
      "scheduledTime": "08:00",
      "scheduledForUtc": "2026-12-18T08:00:00Z",
      "status": "Taken",
      "takenAtUtc": "2026-12-18T08:05:00Z",
      "snoozedUntilUtc": null
    }
  ]
}
```

### `GET /api/v1/doses/weekly-summary`
- **200 OK:** 7-day array (`date`, `dayLabelAr`, `dayLabelEn`, `takenCount`, `totalCount`, `adherencePercent`).

### `POST /api/v1/doses/{id}/take`
- **200 OK:** Marks dose `Taken`, awards `+1` Motivational Star server-side (idempotent: only when transitioning into `Taken` for the first time), and returns updated `{ "dose": ..., "motivationalStars": 13, "starsAwarded": 1, "todayAdherencePercent": 100 }`.

### `POST /api/v1/doses/{id}/snooze`
- **Body (optional):** `{ "minutes": 10 }` (defaults to `10`)
- **200 OK:** Marks dose `Snoozed` with `snoozedUntilUtc = UtcNow + 10 min`.

---

## 8. Appointments (`/api/v1/appointments`) *(Authenticated)*

### `GET /api/v1/appointments`
### `POST /api/v1/appointments`
- **Body:** `{ "facilityId": null, "placeName": "مستشفى النيل التخصصي", "doctorName": "د. خالد العمري", "specialty": "طب باطني", "scheduledAtUtc": "2026-12-20T10:30:00Z", "reminderMinutesBefore": 30, "notes": "..." }`
- **201 Created:** `AppointmentDto`
### `PUT /api/v1/appointments/{id}`
### `DELETE /api/v1/appointments/{id}`

---

## 9. Lab Reports Vault (`/api/v1/labs`) *(Authenticated)*

### `GET /api/v1/labs`
- **200 OK:** List of `LabReportSummaryDto` ordered newest first.

### `GET /api/v1/labs/{id}`
- **200 OK:** `LabReportDetailDto` including `metrics[]` (`testCode`, `nameAr`, `valueText`, `unit`, `referenceRange`, `isAbnormal`) and `status` (`PendingReview`, `Normal`, `NeedsAttention`, `DemoParsed`).

### `POST /api/v1/labs/upload` *(Multipart Form)*
- **Form Fields:** `file` (`PDF`, `JPG`, `PNG` ≤ 10 MB, extension + magic-byte validated), optional `labName`, `title`.
- **Processing:** Saves file via `IFileStorageService`, runs `ILabParserService` (`DemoMockLabParserService`), persists `LabReport` (`Status = DemoParsed`) + parsed `LabMetrics` (e.g., `مختبر النخبة الطبي` sample rows including `PLT: 250 10³/µL`, ref `150 - 400`).
- **201 Created:** `LabReportDetailDto`.

### `GET /api/v1/labs/{id}/file`
- **200 OK:** Authenticated binary file stream (`Content-Type` from validated metadata, `X-Content-Type-Options: nosniff`).
- **404 Not Found:** If missing or not owned by the authenticated user.

---

## 10. Daily Routine, Meals & Rehab (`/api/v1/routine`, `/api/v1/meals`, `/api/v1/rehab`) *(Authenticated)*

### `GET /api/v1/routine/today`
- **200 OK:** `{ "date": "2026-12-18", "waterCups": 5, "waterTarget": 8, "stepsCount": 6420, "stepsTarget": 10000, "activeMinutes": 20, "activeTarget": 30, "sleepHours": 7.5, "reminderEnabled": true, "storageTipAr": "حافظ على أدويتك في مكان بارد وجاف" }`

### `PATCH /api/v1/routine/today`
- **Body:** Partial update (`waterCups`, `waterDelta`, `stepsCount`, `activeMinutes`, `sleepHours`, `reminderEnabled`). Clamped to valid non-negative bounds.
- **200 OK:** Updated `DailyRoutineDto`.

### `GET /api/v1/meals/today`
- **200 OK:** 3 daily meal logs (`Breakfast` `320 kcal`, `Lunch` `450 kcal`, `Dinner` `350 kcal` seeded/auto-initialized for the current day).

### `POST /api/v1/meals/{id}/toggle`
- **200 OK:** Toggles `isCompleted` and returns updated `MealLogDto`.

### `GET /api/v1/rehab/today`
- **200 OK:** `{ "completedCount": 3, "totalCount": 6, "completionPercent": 50, "exercises": [...] }`

### `POST /api/v1/rehab/{exerciseId}/toggle`
- **200 OK:** Toggles `isCompleted` for today's date; awards `+1` Motivational Star server-side **only on first completion for that exercise on that date** (`starsAwarded: 1` or `0`), returning updated rehab progress and `motivationalStars`.
