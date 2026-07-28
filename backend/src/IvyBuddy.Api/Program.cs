using IvyBuddy.Api.Data;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
// Microsoft.AspNetCore.OpenApi is deliberately not referenced: 10.0.10 resolves
// Microsoft.OpenApi 2.2.0, which carries an unpatched high-severity advisory
// (GHSA-v5pm-xwqc-g5wc), and the fixed 3.x line does not compile against the
// ASP.NET Core 10 source generator. Re-add once a patched pairing ships.
// Fail at startup rather than per-request. The usual cause of an empty value is
// running without ASPNETCORE_ENVIRONMENT=Development, which skips
// appsettings.Development.json and leaves the placeholder in appsettings.json.
var connectionString = builder.Configuration.GetConnectionString("IvyBuddy");
if (string.IsNullOrWhiteSpace(connectionString))
{
    throw new InvalidOperationException(
        "ConnectionStrings:IvyBuddy is empty. For local development run with " +
        "ASPNETCORE_ENVIRONMENT=Development (the 'http' launch profile sets it).");
}

builder.Services.AddDbContext<IvyBuddyDbContext>(o => o.UseNpgsql(connectionString));

var app = builder.Build();

// `dotnet run --seed` — migrate, load sample content, exit. Keeps Flutter devs
// unblocked while the IvyEdu content contract is outstanding (CLAUDE.md).
if (args.Contains("--seed"))
{
    await DatabaseSeeder.SeedAsync(app.Services);
    return;
}

app.UseAuthorization();
app.MapControllers();

app.Run();
