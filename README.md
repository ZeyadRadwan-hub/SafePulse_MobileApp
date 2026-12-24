# SafePulse (سيف بلس)

SafePulse is an Arabic-first health companion: a Flutter mobile app backed by an ASP.NET Core API. It provides account and profile management, symptom logging with non-diagnostic triage, facility discovery, medication and appointment tracking, lab-file storage, daily wellness routines, and locally scheduled reminders.

## Download Android APK

[Download Safe_Pulse.apk](https://github.com/ZeyadRadwan-hub/SafePulse_MobileApp/releases/latest/download/Safe_Pulse.apk).

The current `v1.0.0-preview` release predates this filename and uses the reserved `api.example.invalid` address. The download above will be available after the next version-tag workflow publishes the renamed APK against a deployed HTTPS API.

## Project layout

- `mobile/safepulse_app`: Flutter app, Riverpod state, Dio API client, and GoRouter navigation.
- `backend`: ASP.NET Core 10 layered solution (`Domain`, `Application`, `Infrastructure`, `Api`, `Tests`).
- `docs`: architecture and REST API contract.
- `render.yaml`: Render Blueprint for the API and managed PostgreSQL.

Lab extraction and remote push notifications are demo stubs. The simulated alert endpoint is disabled by default. SafePulse is guidance, not diagnosis.

## Linux prerequisites

- .NET SDK 10
- Flutter 3.47.9 / Dart 3.13.7
- Docker Engine and Docker Compose (for local SQL Server or PostgreSQL)
- Android SDK / Android Studio for Android builds and an Android device or emulator

## Run the backend with Docker SQL Server

From the repository root, start the SQL Server container. Supply a strong password that meets SQL Server's password policy:

```bash
export MSSQL_SA_PASSWORD='Replace-With-A-Strong-Development-Password'
docker compose up -d sqlserver

cd backend/src/SafePulse.Api
dotnet user-secrets set "ConnectionStrings:DefaultConnection" \
  "Server=localhost,1433;Database=SafePulseDb;User Id=sa;Password=$MSSQL_SA_PASSWORD;TrustServerCertificate=True;MultipleActiveResultSets=true"
dotnet user-secrets set "Jwt:SigningKey" "$(openssl rand -base64 48)"
dotnet user-secrets set "DemoSeed:Password" "Choose-A-Development-Only-Password"
dotnet ef database update --project ../SafePulse.Infrastructure --startup-project .
dotnet run --launch-profile http
```

Install the EF CLI if `dotnet ef` is unavailable:

```bash
dotnet tool install --global dotnet-ef --version 10.0.16
```

The API listens on `http://localhost:5080`; health is at `http://localhost:5080/api/health`, and the OpenAPI document is available in Development at `/openapi/v1.json`.

## Run the backend with Docker PostgreSQL

Alternatively, start a local PostgreSQL container (choose a strong password):

```bash
export POSTGRES_PASSWORD='Replace-With-A-Strong-Development-Password'
docker run --name safepulse-postgres \
  -e POSTGRES_DB=safepulse \
  -e POSTGRES_USER=safepulse \
  -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
  -p 5432:5432 -d postgres:17

cd backend/src/SafePulse.Api
dotnet user-secrets set "Database:Provider" "Postgres"
dotnet user-secrets set "ConnectionStrings:DefaultConnection" \
  "Host=localhost;Port=5432;Database=safepulse;Username=safepulse;Password=$POSTGRES_PASSWORD"
dotnet user-secrets set "Jwt:SigningKey" "$(openssl rand -base64 48)"
dotnet run --launch-profile http
```

PostgreSQL uses EF Core `EnsureCreated` on a new database; SQL Server uses the checked-in migrations. The Render Blueprint accepts Render's `postgres://` connection URI and converts it to the Npgsql format.

## Run Flutter on Linux and Android

```bash
cd mobile/safepulse_app
flutter pub get
flutter gen-l10n
flutter devices
```

Linux desktop:

```bash
flutter run -d linux --dart-define=API_BASE_URL=http://localhost:5080/api/v1
```

Android emulator (the emulator can reach the host machine at `10.0.2.2`):

```bash
flutter run -d <ANDROID_EMULATOR_ID> \
  --dart-define=API_BASE_URL=http://10.0.2.2:5080/api/v1
```

Physical Android phone on the same Wi-Fi network:

```bash
hostname -I
flutter run -d <ANDROID_DEVICE_ID> \
  --dart-define=API_BASE_URL=http://<LINUX_HOST_LAN_IP>:5080/api/v1
```

Allow inbound port `5080` through the Linux host firewall if enabled. Android debug builds allow cleartext HTTP for local development; release APKs require a reachable HTTPS API. `--dart-define=API_BASE_URL=...` overrides the default on every platform.

## Build `Safe_Pulse.apk`

After deploying the API and configuring its HTTPS base URL:

```bash
./scripts/build_apk.sh https://<API_HOST>/api/v1
```

The APK is written to `mobile/safepulse_app/build/app/outputs/flutter-apk/Safe_Pulse.apk`. Android release builds use the local Android debug key only when no release signing credentials are configured. This produces an installable test build, not a Play Store production signature.

For production signing, either keep an untracked `mobile/safepulse_app/android/key.properties` file based on `key.properties.example`, or set:

```bash
export SAFEPULSE_KEYSTORE_FILE=/absolute/path/to/safepulse-release.jks
export SAFEPULSE_KEYSTORE_PASSWORD='...'
export SAFEPULSE_KEY_ALIAS='...'
export SAFEPULSE_KEY_PASSWORD='...'
```

In GitHub Actions, configure `SAFEPULSE_KEYSTORE_BASE64`, `SAFEPULSE_KEYSTORE_PASSWORD`, `SAFEPULSE_KEY_ALIAS`, and `SAFEPULSE_KEY_PASSWORD` as repository secrets. The workflow runs Flutter dependency installation, localization generation, analysis, and tests on every run. When `API_BASE_URL` is configured, it builds and uploads `Safe_Pulse.apk`; a `v*` tag also attaches it to a GitHub Release. Tag and manual release builds require that repository Actions variable to be set to `https://<API_HOST>/api/v1`.

## Deploy API on Render

`render.yaml` defines a free Docker web service and free PostgreSQL database. To deploy:

1. In Render, choose **New → Blueprint**, connect `ZeyadRadwan-hub/SafePulse_MobileApp`, and select the branch containing `render.yaml`.
2. Review and deploy the `safepulse-api` service and `safepulse-db` database; wait for `GET /api/health` to report `Healthy`.
3. Set the GitHub repository Actions variable `API_BASE_URL` to the service URL plus `/api/v1`, then run the Android workflow or push a `v*` tag.

Render's free web service spins down after inactivity, and its free PostgreSQL database expires 30 days after creation. Its filesystem is ephemeral, so uploaded lab files are not durable there. With demo mode disabled, only the registration condition catalog is seeded; provider and rehab content must be supplied from verified data before those screens have production data. Native Android traffic does not use CORS; Flutter Web deployments must configure `Cors__AllowedOrigins__0`. This Blueprint is for evaluation, not production health data or 24/7 service.

## Tests

```bash
cd mobile/safepulse_app
flutter pub get
flutter gen-l10n
flutter analyze
flutter test

cd ../../backend
dotnet test SafePulse.sln
```
