FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY ["SafePulse.sln", "./"]
COPY ["src/", "src/"]
COPY ["tests/", "tests/"]

RUN dotnet restore "SafePulse.sln"
RUN dotnet publish "src/SafePulse.Api/SafePulse.Api.csproj" \
    -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
ENV ASPNETCORE_ENVIRONMENT=Production
ENV ASPNETCORE_URLS=

COPY --from=build /app/publish .

EXPOSE 8080

ENTRYPOINT ["dotnet", "SafePulse.Api.dll"]
