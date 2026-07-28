namespace IvyBuddy.Api.Domain;

/// <summary>
/// Minimal account shell so the seed can produce linked parent/child data.
/// Real credentials, tokens and role gating belong to the shared auth service
/// (TODO.md phase 3) — deliberately absent here.
/// </summary>
public class ParentAccount
{
    public Guid Id { get; set; }
    public required string Email { get; set; }
    public required string DisplayName { get; set; }
    public DateTimeOffset CreatedAt { get; set; }

    public List<ChildProfile> Children { get; set; } = [];
}

/// <summary>One child under a parent account. One parent, N children.</summary>
public class ChildProfile
{
    public Guid Id { get; set; }
    public Guid ParentAccountId { get; set; }
    public ParentAccount? ParentAccount { get; set; }

    public required string DisplayName { get; set; }

    // Onboarding choices — "Create your Buddy".
    public required string BuddyName { get; set; }

    /// <summary>Sunny | Coral | Sky.</summary>
    public required string BuddyVoice { get; set; }

    /// <summary>Round | Square | Star.</summary>
    public required string BuddyShape { get; set; }

    // Progression. The Learning Engine owns the rules (TODO.md phase 4); these
    // are the persisted result, and the single source of truth for the star
    // pill, the Home level card and Mission Complete.
    public int Level { get; set; } = 1;
    public int Xp { get; set; }

    /// <summary>Index into the four-rung M1 rank ladder.</summary>
    public int RankIndex { get; set; }

    public DateTimeOffset CreatedAt { get; set; }
}
