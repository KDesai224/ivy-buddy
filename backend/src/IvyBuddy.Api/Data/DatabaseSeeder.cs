using Microsoft.EntityFrameworkCore;

namespace IvyBuddy.Api.Data;

public static class DatabaseSeeder
{
    /// <summary>
    /// Applies pending migrations, then writes <see cref="SeedData"/> if the
    /// database is empty. Idempotent: safe to run on every start, a no-op once
    /// seeded. <c>docker compose down -v</c> forces a fresh seed.
    /// </summary>
    public static async Task SeedAsync(IServiceProvider services, CancellationToken ct = default)
    {
        await using var scope = services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<IvyBuddyDbContext>();
        var config = scope.ServiceProvider.GetRequiredService<IConfiguration>();
        var log = scope.ServiceProvider.GetRequiredService<ILoggerFactory>().CreateLogger(nameof(DatabaseSeeder));

        await db.Database.MigrateAsync(ct);

        if (await db.Lessons.AnyAsync(ct) || await db.ParentAccounts.AnyAsync(ct))
        {
            log.LogInformation("Seed skipped: database already has content.");
            return;
        }

        var now = DateTimeOffset.UtcNow;
        var assetBaseUrl = config["Assets:BaseUrl"]
            ?? throw new InvalidOperationException("Assets:BaseUrl is not configured.");

        db.ParentAccounts.Add(SeedData.BuildParent(now));
        db.Lessons.AddRange(SeedData.BuildLessons(now, assetBaseUrl));
        await db.SaveChangesAsync(ct);

        log.LogInformation("Seeded 1 parent, 2 children and 3 lessons. Assets base: {BaseUrl}", assetBaseUrl);
    }
}
