using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using SafePulse.Application.Abstractions;
using SafePulse.Domain.Entities;
using SafePulse.Infrastructure.Auth;
using SafePulse.Infrastructure.Persistence;
using SafePulse.Infrastructure.Services;
using SafePulse.Infrastructure.Storage;

namespace SafePulse.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("ConnectionStrings:DefaultConnection must be configured (e.g. via dotnet user-secrets).");
        var provider = configuration["Database:Provider"]?.Trim() ?? "SqlServer";

        services.Configure<JwtOptions>(configuration.GetSection(JwtOptions.SectionName));

        services.AddDbContext<SafePulseDbContext>(options =>
        {
            if (provider.Equals("Postgres", StringComparison.OrdinalIgnoreCase))
            {
                var postgresConnectionString =
                    PostgresConnectionStringParser.Normalize(connectionString);
                options.UseNpgsql(postgresConnectionString, postgres =>
                    postgres.MigrationsAssembly(typeof(SafePulseDbContext).Assembly.FullName));
            }
            else
            {
                options.UseSqlServer(connectionString, sql =>
                    sql.MigrationsAssembly(typeof(SafePulseDbContext).Assembly.FullName));
            }
        });

        services.AddScoped<IPasswordHasher<User>, PasswordHasher<User>>();
        services.AddScoped<IJwtTokenGenerator, JwtTokenGenerator>();
        services.AddScoped<IAuthService, AuthService>();
        services.AddSingleton<IFileStorageService, LocalFileStorageService>();
        services.AddScoped<ILabParserService, DemoMockLabParserService>();
        services.AddScoped<IPushNotificationService, LoggingPushNotificationService>();
        services.AddScoped<DevDataSeeder>();

        return services;
    }
}
