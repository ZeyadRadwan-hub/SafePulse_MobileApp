FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY ["backend/SafePulse.sln", "backend/"]
COPY ["backend/src/", "backend/src/"]
COPY ["backend/tests/", "backend/tests/"]

RUN dotnet restore "backend/SafePulse.sln"
RUN dotnet publish "backend/src/SafePulse.Api/SafePulse.Api.csproj" \
    -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
ENV ASPNETCORE_ENVIRONMENT=Production
ENV ASPNETCORE_URLS=

COPY --from=build /app/publish .

EXPOSE 8080

ENTRYPOINT ["dotnet", "SafePulse.Api.dll"]
