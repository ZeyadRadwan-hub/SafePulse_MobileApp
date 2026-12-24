using Npgsql;

namespace SafePulse.Infrastructure.Persistence;

public static class PostgresConnectionStringParser
{
    public static string Normalize(string connectionString)
    {
        if (!Uri.TryCreate(connectionString, UriKind.Absolute, out var uri) ||
            (uri.Scheme != "postgres" && uri.Scheme != "postgresql"))
        {
            return connectionString;
        }

        var database = Uri.UnescapeDataString(uri.AbsolutePath.Trim('/'));
        if (string.IsNullOrWhiteSpace(uri.Host) || string.IsNullOrWhiteSpace(database))
        {
            throw new InvalidOperationException(
                "The PostgreSQL URI must include a host and database name.");
        }

        var builder = new NpgsqlConnectionStringBuilder
        {
            Host = uri.Host,
            Port = uri.Port > 0 ? uri.Port : 5432,
            Database = database
        };

        var userInfo = uri.UserInfo;
        var separator = userInfo.IndexOf(':');
        if (separator >= 0)
        {
            builder.Username = Uri.UnescapeDataString(userInfo[..separator]);
            builder.Password = Uri.UnescapeDataString(userInfo[(separator + 1)..]);
        }
        else if (!string.IsNullOrWhiteSpace(userInfo))
        {
            builder.Username = Uri.UnescapeDataString(userInfo);
        }

        foreach (var option in uri.Query.TrimStart('?').Split('&', StringSplitOptions.RemoveEmptyEntries))
        {
            var pair = option.Split('=', 2);
            var key = Uri.UnescapeDataString(pair[0]);
            var value = pair.Length == 2 ? Uri.UnescapeDataString(pair[1]) : string.Empty;
            if (key.Length > 0)
            {
                builder[key] = value;
            }
        }

        return builder.ConnectionString;
    }
}
