using System.Linq.Expressions;
using System.Text.Json;
using IvyBuddy.Api.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace IvyBuddy.Api.Data;

public class IvyBuddyDbContext(DbContextOptions<IvyBuddyDbContext> options) : DbContext(options)
{
    public DbSet<ParentAccount> ParentAccounts => Set<ParentAccount>();
    public DbSet<ChildProfile> ChildProfiles => Set<ChildProfile>();
    public DbSet<Lesson> Lessons => Set<Lesson>();
    public DbSet<McqItem> McqItems => Set<McqItem>();
    public DbSet<MindMapSpec> MindMapSpecs => Set<MindMapSpec>();
    public DbSet<TeachPrompt> TeachPrompts => Set<TeachPrompt>();
    public DbSet<CorrectionItem> CorrectionItems => Set<CorrectionItem>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<ParentAccount>(e =>
        {
            e.HasIndex(x => x.Email).IsUnique();
            e.Property(x => x.Email).HasMaxLength(320);
            e.Property(x => x.DisplayName).HasMaxLength(120);
            e.HasMany(x => x.Children)
                .WithOne(x => x.ParentAccount!)
                .HasForeignKey(x => x.ParentAccountId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        b.Entity<ChildProfile>(e =>
        {
            e.Property(x => x.DisplayName).HasMaxLength(120);
            e.Property(x => x.BuddyName).HasMaxLength(60);
            e.Property(x => x.BuddyVoice).HasMaxLength(30);
            e.Property(x => x.BuddyShape).HasMaxLength(30);
        });

        b.Entity<Lesson>(e =>
        {
            e.HasIndex(x => x.Slug).IsUnique();
            e.HasIndex(x => x.Sequence);
            e.Property(x => x.Slug).HasMaxLength(80);
            e.JsonbList(x => x.Concepts);
            e.JsonbList(x => x.ImageUrls);

            // One of each activity per lesson, deleted with it.
            e.HasOne(x => x.Mcq).WithOne(x => x.Lesson!)
                .HasForeignKey<McqItem>(x => x.LessonId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.MindMap).WithOne(x => x.Lesson!)
                .HasForeignKey<MindMapSpec>(x => x.LessonId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.TeachPrompt).WithOne(x => x.Lesson!)
                .HasForeignKey<TeachPrompt>(x => x.LessonId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.Correction).WithOne(x => x.Lesson!)
                .HasForeignKey<CorrectionItem>(x => x.LessonId).OnDelete(DeleteBehavior.Cascade);
        });

        b.Entity<McqItem>(e => e.JsonbList(x => x.Options));

        b.Entity<MindMapSpec>(e =>
        {
            e.JsonbList(x => x.Slots);
            e.JsonbList(x => x.DistractorChips);
        });

        b.Entity<TeachPrompt>(e => e.JsonbList(x => x.ExpectedConceptKeys));

        b.Entity<CorrectionItem>(e => e.JsonbList(x => x.DistractorSentences));
    }
}

file static class JsonbExtensions
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web);

    /// <summary>
    /// Maps a list property to a Postgres <c>jsonb</c> column. Lesson, MCQ,
    /// mind-map and correction content all have variable, nested shapes — the
    /// stated reason Postgres was chosen over SQL Server (CLAUDE.md).
    /// </summary>
    public static void JsonbList<TEntity, TItem>(
        this EntityTypeBuilder<TEntity> builder,
        Expression<Func<TEntity, List<TItem>>> property)
        where TEntity : class
    {
        builder.Property(property)
            .HasColumnType("jsonb")
            .HasConversion(
                v => JsonSerializer.Serialize(v, Options),
                v => JsonSerializer.Deserialize<List<TItem>>(v, Options) ?? new List<TItem>(),
                new ValueComparer<List<TItem>>(
                    (a, c) => JsonSerializer.Serialize(a, Options) == JsonSerializer.Serialize(c, Options),
                    v => JsonSerializer.Serialize(v, Options).GetHashCode(),
                    v => JsonSerializer.Deserialize<List<TItem>>(JsonSerializer.Serialize(v, Options), Options)!));
    }
}
