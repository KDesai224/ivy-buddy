using IvyBuddy.Api.Data;
using IvyBuddy.Api.Domain;

namespace IvyBuddy.Api.Tests;

/// <summary>
/// Guards the one invariant the content schema exists to enforce: a lesson's
/// concepts are the shared spine across the MCQ, the mind map and the teach
/// prompt. If an author can drift them apart silently, the schema has failed at
/// the job CLAUDE.md set it. These run against <see cref="SeedData"/>, but the
/// same assertions are what content validation should apply to IvyEdu material.
/// </summary>
public class SeedDataTests
{
    private const string AssetBase = "https://cdn.example.test/ivybuddy-assets";

    private static List<Lesson> Lessons() => SeedData.BuildLessons(DateTimeOffset.UnixEpoch, AssetBase);

    public static TheoryData<string> LessonSlugs()
    {
        var data = new TheoryData<string>();
        foreach (var lesson in Lessons())
        {
            data.Add(lesson.Slug);
        }

        return data;
    }

    private static Lesson Lesson(string slug) => Lessons().Single(l => l.Slug == slug);

    [Fact]
    public void Slugs_are_unique()
    {
        var slugs = Lessons().Select(l => l.Slug).ToList();

        Assert.Equal(slugs.Count, slugs.Distinct().Count());
    }

    [Theory]
    [MemberData(nameof(LessonSlugs))]
    public void Every_lesson_has_a_full_activity_loop(string slug)
    {
        var lesson = Lesson(slug);

        Assert.NotEmpty(lesson.Concepts);
        Assert.NotNull(lesson.Mcq);
        Assert.NotNull(lesson.MindMap);
        Assert.NotNull(lesson.TeachPrompt);
        Assert.NotNull(lesson.Correction);
    }

    [Theory]
    [MemberData(nameof(LessonSlugs))]
    public void Concept_keys_are_unique_within_a_lesson(string slug)
    {
        var keys = Lesson(slug).Concepts.Select(c => c.Key).ToList();

        Assert.Equal(keys.Count, keys.Distinct().Count());
    }

    [Theory]
    [MemberData(nameof(LessonSlugs))]
    public void Activities_only_reference_concepts_the_lesson_declares(string slug)
    {
        var lesson = Lesson(slug);
        var declared = lesson.Concepts.Select(c => c.Key).ToHashSet();

        var referenced = lesson.Mcq!.Options.Select(o => o.ConceptKey).OfType<string>()
            .Concat(lesson.MindMap!.Slots.Select(s => s.ConceptKey))
            .Concat(lesson.TeachPrompt!.ExpectedConceptKeys)
            .Distinct();

        Assert.All(referenced, key => Assert.Contains(key, declared));
    }

    [Theory]
    [MemberData(nameof(LessonSlugs))]
    public void Mcq_option_count_matches_its_declared_format(string slug)
    {
        var mcq = Lesson(slug).Mcq!;

        Assert.Equal((int)mcq.Format, mcq.Options.Count);
        Assert.InRange(mcq.CorrectIndex, 0, mcq.Options.Count - 1);
    }

    [Fact]
    public void Both_Mcq_formats_are_represented_so_the_renderer_has_test_content()
    {
        var formats = Lessons().Select(l => l.Mcq!.Format).Distinct();

        Assert.Equal([McqFormat.TwoAnswer, McqFormat.FourAnswer], formats.Order());
    }

    [Theory]
    [MemberData(nameof(LessonSlugs))]
    public void Mind_map_distractors_are_not_also_answers(string slug)
    {
        var lesson = Lesson(slug);
        var answers = lesson.MindMap!.Slots
            .Select(s => lesson.Concepts.Single(c => c.Key == s.ConceptKey).Label)
            .ToHashSet(StringComparer.OrdinalIgnoreCase);

        Assert.All(lesson.MindMap.DistractorChips, chip => Assert.DoesNotContain(chip, answers));
    }

    [Theory]
    [MemberData(nameof(LessonSlugs))]
    public void Correction_distractors_never_include_the_correct_sentence(string slug)
    {
        var correction = Lesson(slug).Correction!;

        Assert.DoesNotContain(correction.CorrectSentence, correction.DistractorSentences);
        Assert.NotEqual(correction.CorrectSentence, correction.BuddyWrongUtterance);
    }

    [Theory]
    [MemberData(nameof(LessonSlugs))]
    public void Assets_are_stored_as_references_not_blobs(string slug)
    {
        var lesson = Lesson(slug);

        var urls = new[] { lesson.NarrationAudioUrl, lesson.Correction!.PronunciationAudioUrl }
            .OfType<string>()
            .Concat(lesson.ImageUrls);

        Assert.All(urls, url => Assert.StartsWith(AssetBase, url, StringComparison.Ordinal));
    }
}
