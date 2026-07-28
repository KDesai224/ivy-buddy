namespace IvyBuddy.Api.Domain;

/// <summary>
/// One concept the lesson teaches — the shared spine across every activity in
/// the loop. The prototype hard-wires sunlight / water / air into the lesson
/// chips, the MCQ, the mind map and the correction answer; that reuse is
/// pedagogically deliberate, so the schema names it once here and every other
/// activity refers back to it by <see cref="Key"/> rather than repeating the
/// string.
/// </summary>
/// <param name="Key">Stable identifier, referenced by MCQ options, mind-map slots and teach prompts.</param>
/// <param name="Label">Child-facing text, e.g. "SUNLIGHT".</param>
/// <param name="Emoji">Chip glyph, e.g. "☀️".</param>
/// <param name="Tint">Design-system colour token: amber | blue | mint | coral.</param>
public sealed record Concept(string Key, string Label, string Emoji, string Tint);

/// <summary>A lesson: the prose the child reads before teaching it back to Buddy.</summary>
public class Lesson
{
    public Guid Id { get; set; }

    /// <summary>URL-safe identifier, e.g. "plants-photosynthesis".</summary>
    public required string Slug { get; set; }

    /// <summary>Position in the curriculum; drives "today's lesson".</summary>
    public int Sequence { get; set; }

    /// <summary>Header eyebrow, e.g. "LESSON 3 · PLANTS".</summary>
    public required string UnitLabel { get; set; }

    /// <summary>Card/screen title, e.g. "How plants make their food".</summary>
    public required string Title { get; set; }

    /// <summary>In-body headline, e.g. "Plants are tiny food factories!".</summary>
    public required string Headline { get; set; }

    /// <summary>Lesson prose at a ~6–10-year-old reading level.</summary>
    public required string Body { get; set; }

    /// <summary>Optional aside rendered as the coral FUN FACT card.</summary>
    public string? FunFact { get; set; }

    /// <summary>Term highlighted in green inside <see cref="FunFact"/>, e.g. "photosynthesis".</summary>
    public string? FunFactTerm { get; set; }

    /// <summary>jsonb. The concept spine — see <see cref="Concept"/>.</summary>
    public List<Concept> Concepts { get; set; } = [];

    /// <summary>Object-storage URL for "TAP TO HEAR BUDDY READ IT". Reference only — never a blob.</summary>
    public string? NarrationAudioUrl { get; set; }

    /// <summary>jsonb. Object-storage URLs. Text + image + audio only; no video in M1.</summary>
    public List<string> ImageUrls { get; set; } = [];

    public DateTimeOffset CreatedAt { get; set; }

    public McqItem? Mcq { get; set; }
    public MindMapSpec? MindMap { get; set; }
    public TeachPrompt? TeachPrompt { get; set; }
    public CorrectionItem? Correction { get; set; }
}

/// <summary>
/// M1 supports both the 2-answer and the 4-answer (Cambridge YLE) format. The
/// option count is derived from <see cref="McqItem.Options"/>; this enum records
/// which format the item was authored as, so content can be filtered and the
/// renderer can lay it out accordingly.
/// </summary>
public enum McqFormat
{
    TwoAnswer = 2,
    FourAnswer = 4,
}

/// <param name="Label">Option text as the child reads it.</param>
/// <param name="ConceptKey">Optional link back to a <see cref="Concept"/> on the lesson.</param>
public sealed record McqOption(string Label, string? ConceptKey);

/// <summary>The Quick check gate: the child cannot teach what they have not understood.</summary>
public class McqItem
{
    public Guid Id { get; set; }
    public Guid LessonId { get; set; }
    public Lesson? Lesson { get; set; }

    public McqFormat Format { get; set; }

    /// <summary>The question, e.g. "What do plants use to make their own food?".</summary>
    public required string Stem { get; set; }

    /// <summary>jsonb. 2 or 4 options, in display order.</summary>
    public List<McqOption> Options { get; set; } = [];

    /// <summary>Zero-based index into <see cref="Options"/>.</summary>
    public int CorrectIndex { get; set; }

    /// <summary>Shown under a wrong pick, e.g. "Not quite — think about what a plant drinks and soaks up.".</summary>
    public required string WrongAnswerHint { get; set; }
}

/// <param name="ConceptKey">The one concept this slot accepts.</param>
/// <param name="PromptLabel">
/// Ghost text shown in the empty slot. The prototype labels each slot with its own
/// answer ("Sunlight?"), which turns recall into matching — see the open pedagogy
/// question in TODO.md. Nullable so a slot can be left unlabelled.
/// </param>
public sealed record MindMapSlot(string ConceptKey, string? PromptLabel);

/// <summary>Drag-and-drop concept map built around a centre node.</summary>
public class MindMapSpec
{
    public Guid Id { get; set; }
    public Guid LessonId { get; set; }
    public Lesson? Lesson { get; set; }

    /// <summary>Centre node text, e.g. "PHOTOSYNTHESIS".</summary>
    public required string CentreLabel { get; set; }

    /// <summary>jsonb. N slots, each accepting exactly one concept.</summary>
    public List<MindMapSlot> Slots { get; set; } = [];

    /// <summary>jsonb. Tray chips that belong in no slot, e.g. "Soil", "Sugar".</summary>
    public List<string> DistractorChips { get; set; } = [];

    /// <summary>Shown when a chip is dropped where it does not belong.</summary>
    public required string WrongDropHint { get; set; }
}

/// <summary>The teach-back prompt the child answers out loud.</summary>
public class TeachPrompt
{
    public Guid Id { get; set; }
    public Guid LessonId { get; set; }
    public Lesson? Lesson { get; set; }

    /// <summary>e.g. "How do plants make their food?".</summary>
    public required string PromptText { get; set; }

    /// <summary>Revealed by the Hint button.</summary>
    public required string Hint { get; set; }

    /// <summary>
    /// jsonb. Concept keys a passing explanation should mention. AppState's own
    /// comment flags the M1 approach as rule/keyword matching rather than
    /// open-ended NLU — confirm against IvyEdu's scoring rubric before the
    /// Learning Engine consumes this.
    /// </summary>
    public List<string> ExpectedConceptKeys { get; set; } = [];
}

/// <summary>Buddy is confidently wrong; the child fixes him. The core mechanic.</summary>
public class CorrectionItem
{
    public Guid Id { get; set; }
    public Guid LessonId { get; set; }
    public Lesson? Lesson { get; set; }

    /// <summary>Buddy's deliberate error, e.g. "Plants make their food from milk and sand.".</summary>
    public required string BuddyWrongUtterance { get; set; }

    /// <summary>The sentence the child must pick.</summary>
    public required string CorrectSentence { get; set; }

    /// <summary>jsonb. Plausible-but-wrong alternatives, shuffled in with the correct sentence.</summary>
    public List<string> DistractorSentences { get; set; } = [];

    /// <summary>Shown after any wrong trial, e.g. "Almost — remember the three things from the lesson.".</summary>
    public required string WrongAttemptHint { get; set; }

    /// <summary>Object-storage URL of Buddy pronouncing <see cref="CorrectSentence"/>.</summary>
    public string? PronunciationAudioUrl { get; set; }
}
