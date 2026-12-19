using FluentValidation;
using Microsoft.Extensions.DependencyInjection;
using SafePulse.Application.Auth;
using SafePulse.Application.Symptoms;

namespace SafePulse.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddValidatorsFromAssemblyContaining<RegisterRequestValidator>();
        services.AddScoped<ITriageService, DeterministicTriageService>();
        return services;
    }
}
