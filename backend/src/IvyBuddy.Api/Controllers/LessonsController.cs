using IvyBuddy.Api.Data;
using IvyBuddy.Api.Domain;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace IvyBuddy.Api.Controllers;

/// <summary>
/// Content Service read surface. Authoring/admin endpoints are phase 2 `P2` and
/// deliberately absent; every route here is unauthenticated until the shared
/// auth service lands (TODO.md phase 3).
/// </summary>
[ApiController]
[Route("api/lessons")]
public class LessonsController(IvyBuddyDbContext db) : ControllerBase
{
    /// <summary>Lessons available to a child, in curriculum order.</summary>
    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<LessonSummaryDto>>> List(
        [FromQuery] Guid childId, CancellationToken ct)
    {
        if (!await db.ChildProfiles.AnyAsync(c => c.Id == childId, ct))
        {
            return NotFound($"No child profile {childId}.");
        }

        // Every lesson is offered to every child for now. Per-child assignment
        // depends on the M1 cut and on IvyEdu's curriculum model.
        var lessons = await db.Lessons
            .OrderBy(l => l.Sequence)
            .Select(l => new LessonSummaryDto(l.Id, l.Slug, l.Sequence, l.UnitLabel, l.Title))
            .ToListAsync(ct);

        return Ok(lessons);
    }

    /// <summary>
    /// The lesson the child should be shown on Home.
    ///
    /// Placeholder rule: the lowest-numbered lesson. The real rule needs session
    /// history, which the Learning Engine owns (TODO.md phase 4) — until then
    /// this is stable and demo-safe, not correct.
    /// </summary>
    [HttpGet("today")]
    public async Task<ActionResult<LessonDto>> Today([FromQuery] Guid childId, CancellationToken ct)
    {
        if (!await db.ChildProfiles.AnyAsync(c => c.Id == childId, ct))
        {
            return NotFound($"No child profile {childId}.");
        }

        var lesson = await Query().OrderBy(l => l.Sequence).FirstOrDefaultAsync(ct);

        return lesson is null ? NotFound("No lessons have been published.") : Ok(LessonDto.From(lesson));
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<LessonDto>> GetById(Guid id, CancellationToken ct)
    {
        var lesson = await Query().FirstOrDefaultAsync(l => l.Id == id, ct);

        return lesson is null ? NotFound($"No lesson {id}.") : Ok(LessonDto.From(lesson));
    }

    private IQueryable<Lesson> Query() => db.Lessons
        .AsNoTracking()
        .Include(l => l.Mcq)
        .Include(l => l.MindMap)
        .Include(l => l.TeachPrompt)
        .Include(l => l.Correction);
}

public sealed record LessonSummaryDto(Guid Id, string Slug, int Sequence, string UnitLabel, string Title);

/// <summary>A lesson and every activity in its loop, in one round trip.</summary>
public sealed record LessonDto(
    Guid Id,
    string Slug,
    int Sequence,
    string UnitLabel,
    string Title,
    string Headline,
    string Body,
    string? FunFact,
    string? FunFactTerm,
    IReadOnlyList<Concept> Concepts,
    string? NarrationAudioUrl,
    IReadOnlyList<string> ImageUrls,
    McqDto? Mcq,
    MindMapDto? MindMap,
    TeachPromptDto? TeachPrompt,
    CorrectionDto? Correction)
{
    public static LessonDto From(Lesson l) => new(
        l.Id, l.Slug, l.Sequence, l.UnitLabel, l.Title, l.Headline, l.Body,
        l.FunFact, l.FunFactTerm, l.Concepts, l.NarrationAudioUrl, l.ImageUrls,
        l.Mcq is null ? null
            : new McqDto((int)l.Mcq.Format, l.Mcq.Stem, l.Mcq.Options, l.Mcq.CorrectIndex, l.Mcq.WrongAnswerHint),
        l.MindMap is null ? null
            : new MindMapDto(l.MindMap.CentreLabel, l.MindMap.Slots, l.MindMap.DistractorChips, l.MindMap.WrongDropHint),
        l.TeachPrompt is null ? null
            : new TeachPromptDto(l.TeachPrompt.PromptText, l.TeachPrompt.Hint, l.TeachPrompt.ExpectedConceptKeys),
        l.Correction is null ? null
            : new CorrectionDto(l.Correction.BuddyWrongUtterance, l.Correction.CorrectSentence,
                l.Correction.DistractorSentences, l.Correction.WrongAttemptHint, l.Correction.PronunciationAudioUrl));
}

// CorrectIndex is sent to the client because the prototype grades the MCQ
// locally. Once the Learning Engine owns scoring (TODO.md phase 4) it should
// come out of this payload — a child with a proxy can read the answer key.
public sealed record McqDto(int OptionCount, string Stem, IReadOnlyList<McqOption> Options, int CorrectIndex, string WrongAnswerHint);

public sealed record MindMapDto(string CentreLabel, IReadOnlyList<MindMapSlot> Slots, IReadOnlyList<string> DistractorChips, string WrongDropHint);

public sealed record TeachPromptDto(string PromptText, string Hint, IReadOnlyList<string> ExpectedConceptKeys);

public sealed record CorrectionDto(string BuddyWrongUtterance, string CorrectSentence, IReadOnlyList<string> DistractorSentences, string WrongAttemptHint, string? PronunciationAudioUrl);
