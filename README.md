# SafePulse (سيف بلس)

Flutter 3.47 / Dart 3.13 client and ASP.NET Core 10 API for a privacy-focused Arabic-first health companion.

## Download Android APK

[Download app-release.apk](https://github.com/ZeyadRadwan-hub/SafePulse_MobileApp/releases/download/v1.0.0-preview/app-release.apk) (`v1.0.0-preview`)

1. Download `app-release.apk`.
2. Allow **Install unknown apps** for your browser or file manager, then open the APK and install.

Status: UI preview only; live login and data require rebuilding after the permanent HTTPS API is deployed.

## Architecture

- `mobile/safepulse_app`: Flutter app, Riverpod state, Dio API client, GoRouter navigation.
- `backend`: ASP.NET Core 10 layered solution (`Domain`, `Application`, `Infrastructure`, `Api`, `Tests`).
- `docs`: architecture and REST API contract.
- SQL Server LocalDB is the default development database.

## Real vs Demo

| Capability | Status |
| --- | --- |
| JWT access tokens and rotating refresh tokens | Real |
| SQL Server profile, symptoms, doses, appointments, labs, routine and rehab data | Real |
| Ownership/IDOR checks and lab file ownership checks | Real |
| Deterministic symptom triage and Haversine facility search | Real |
| Server-side motivational stars | Real |
| Lab extraction service | Demo: `DemoMockLabParserService` returns `DemoParsed` sample metrics |
| Remote push notifications | Demo stub: `LoggingPushNotificationService` |
| `POST /api/v1/alerts/simulate` 128 BPM alert | Development-only demo |

This app is guidance, not diagnosis. The symptoms and profile screens show the required medical disclaimer. The 128 BPM overlay directs users to `tel:123` and is not a diagnosis.

## Prerequisites

- Windows with `.NET SDK 10.0.405`
- Flutter 3.47.9 and Dart 3.13.7
- SQL Server LocalDB/MSSQLLocalDB
- NuGet is automatically downloaded by the Flutter Windows CMake build if needed; no NuGet package is required for normal application execution.

## Backend Setup

From the repository root:

```powershell
cd backend\src\SafePulse.Api
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=(localdb)\MSSQLLocalDB;Database=SafePulseDb;Trusted_Connection=True;TrustServerCertificate=True;MultipleActiveResultSets=true"
dotnet user-secrets set "Jwt:SigningKey" "<generate-a-long-random-secret>"
dotnet user-secrets set "DemoSeed:Password" "<choose-a-development-only-password>"
dotnet ef database update --project ..\SafePulse.Infrastructure --startup-project .
dotnet run --launch-profile http
```

Do not print or commit user-secret values. The demo account email is `ahmed.mohamed@email.com`; inspect the password locally with:

```powershell
dotnet user-secrets list --project backend\src\SafePulse.Api\SafePulse.Api.csproj
```

API:

- http://localhost:5080
- Health: http://localhost:5080/api/health
- OpenAPI: http://localhost:5080/openapi/v1.json

## Flutter

```powershell
cd mobile\safepulse_app
flutter pub get
flutter gen-l10n
```

Windows:

```powershell
flutter run -d windows
```

Android emulator:

```powershell
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:5080/api/v1
```

Physical phone on the same LAN:

```powershell
flutter run --dart-define=API_BASE_URL=http://<LAN_IP>:5080/api/v1
```

The Android debug manifest enables cleartext HTTP only in debug builds. Release builds must use HTTPS and must not enable cleartext traffic.

## Verification

```powershell
cd mobile\safepulse_app
flutter gen-l10n
flutter analyze
flutter test

cd ..\..\backend
dotnet test .\SafePulse.sln
```

## Optional Docker SQL Server

A Docker setup can use SQL Server 2022 on port `1433`:

```yaml
services:
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      ACCEPT_EULA: "Y"
      MSSQL_SA_PASSWORD: "${MSSQL_SA_PASSWORD}"
    ports:
      - "1433:1433"
```

Set `MSSQL_SA_PASSWORD` outside source control, then point `ConnectionStrings:DefaultConnection` to `Server=localhost,1433;Database=SafePulseDb;User Id=sa;Password=<secret>;TrustServerCertificate=True`.

## 24/7 Free Cloud Deploy

Build the API container from the repository root:

```powershell
docker build -f backend/Dockerfile -t safepulse-api .
```

Set these environment variables on the Linux/Docker host:

| Variable | Example/purpose |
| --- | --- |
| `ASPNETCORE_ENVIRONMENT` | `Production` |
| `PORT` | Port assigned by the host, typically `8080` |
| `Database__Provider` | `Postgres` or `SqlServer` |
| `ConnectionStrings__DefaultConnection` | PostgreSQL or SQL Server connection string |
| `Jwt__SigningKey` | Random secret of at least 32 characters |
| `Jwt__Issuer` | `SafePulse.Api` |
| `Jwt__Audience` | `SafePulse.Mobile` |
| `Features__EnableDemoSimulation` | `false` unless demo alerts are intentionally enabled |
| `Cors__AllowedOrigins__0` | Public Flutter web origin, for example `https://app.example.com` |

PostgreSQL startup uses EF Core `EnsureCreatedAsync()` on an empty database. SQL Server keeps its normal `MigrateAsync()` path. Demo seeding and alert simulation stay disabled unless `Features__EnableDemoSimulation=true` is explicitly set.

When the permanent API URL is known, build the Android release APK:

```powershell
cd mobile\safepulse_app
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api/v1
```
