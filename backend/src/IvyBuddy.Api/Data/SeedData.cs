using IvyBuddy.Api.Domain;

namespace IvyBuddy.Api.Data;

/// <summary>
/// Sample content so Flutter devs are not blocked waiting on real IvyEdu
/// material (CLAUDE.md). Deliberately built against the <em>format spec</em>:
/// the shapes are the contract, the words are placeholders and every one of
/// them is expected to be replaced.
///
/// Pure factory — no EF, no DB — so the concept-key wiring can be asserted in
/// unit tests without a database.
/// </summary>
public static class SeedData
{
    public const string ParentEmail = "parent@ivybuddy.test";

    /// <summary>Deterministic ids, so re-seeding is idempotent and clients can hard-code them in fixtures.</summary>
    public static class Ids
    {
        public static readonly Guid Parent = new("11111111-1111-1111-1111-111111111111");
        public static readonly Guid ChildMaya = new("22222222-2222-2222-2222-222222222222");
        public static readonly Guid ChildRohan = new("22222222-2222-2222-2222-222222222223");
        public static readonly Guid LessonPlants = new("33333333-3333-3333-3333-333333333331");
        public static readonly Guid LessonPresentTense = new("33333333-3333-3333-3333-333333333332");
        public static readonly Guid LessonSequences = new("33333333-3333-3333-3333-333333333333");
    }

    public static ParentAccount BuildParent(DateTimeOffset now) => new()
    {
        Id = Ids.Parent,
        Email = ParentEmail,
        DisplayName = "Test Parent",
        CreatedAt = now,
        Children =
        [
            new ChildProfile
            {
                Id = Ids.ChildMaya,
                ParentAccountId = Ids.Parent,
                DisplayName = "Maya",
                BuddyName = "Buddy",
                BuddyVoice = "Sunny",
                BuddyShape = "Round",
                Level = 2,
                Xp = 120,
                RankIndex = 1,
                CreatedAt = now,
            },
            new ChildProfile
            {
                Id = Ids.ChildRohan,
                ParentAccountId = Ids.Parent,
                DisplayName = "Rohan",
                BuddyName = "Zip",
                BuddyVoice = "Sky",
                BuddyShape = "Star",
                Level = 1,
                Xp = 40,
                RankIndex = 0,
                CreatedAt = now,
            },
        ],
    };

    /// <param name="assetBaseUrl">Object-storage origin, e.g. the local MinIO bucket. References only — binaries never enter Postgres.</param>
    public static List<Lesson> BuildLessons(DateTimeOffset now, string assetBaseUrl)
    {
        var baseUrl = assetBaseUrl.TrimEnd('/');
        string Audio(string name) => $"{baseUrl}/audio/{name}.wav";
        string Image(string name) => $"{baseUrl}/images/{name}.png";

        return
        [
            new Lesson
            {
                Id = Ids.LessonPlants,
                Slug = "plants-photosynthesis",
                Sequence = 3,
                UnitLabel = "LESSON 3 · PLANTS",
                Title = "How plants make their food",
                Headline = "Plants are tiny food factories!",
                Body = "Plants do not eat lunch like you do. They make their own food inside "
                     + "their leaves. To do it they need sunlight, water and air.",
                FunFact = "The big word for this is photosynthesis. It means making food from light!",
                FunFactTerm = "photosynthesis",
                Concepts =
                [
                    new Concept("sunlight", "SUNLIGHT", "☀️", "amber"),
                    new Concept("water", "WATER", "💧", "blue"),
                    new Concept("air", "AIR", "💨", "mint"),
                ],
                NarrationAudioUrl = Audio("plants-photosynthesis-narration"),
                ImageUrls = [Image("plants-photosynthesis-leaf")],
                CreatedAt = now,
                Mcq = new McqItem
                {
                    Format = McqFormat.FourAnswer,
                    Stem = "What do plants use to make their own food?",
                    Options =
                    [
                        new McqOption("Sunlight, water and air", null),
                        new McqOption("Milk and sand", null),
                        new McqOption("Only water", "water"),
                        new McqOption("Sugar from the shop", null),
                    ],
                    CorrectIndex = 0,
                    WrongAnswerHint = "Not quite — think about what a plant drinks and soaks up.",
                },
                MindMap = new MindMapSpec
                {
                    CentreLabel = "PHOTOSYNTHESIS",
                    Slots =
                    [
                        new MindMapSlot("sunlight", "Sunlight?"),
                        new MindMapSlot("water", "Water?"),
                        new MindMapSlot("air", "Air?"),
                    ],
                    DistractorChips = ["Soil", "Sugar"],
                    WrongDropHint = "That one doesn't belong here",
                },
                TeachPrompt = new TeachPrompt
                {
                    PromptText = "How do plants make their food?",
                    Hint = "Tell Buddy: plants use sunlight, water and air to make food.",
                    ExpectedConceptKeys = ["sunlight", "water", "air"],
                },
                Correction = new CorrectionItem
                {
                    BuddyWrongUtterance = "Plants make their food from milk and sand.",
                    CorrectSentence = "Plants make their food from sunlight, water and air!",
                    DistractorSentences =
                    [
                        "Plants make their food from milk and cookies.",
                        "Plants buy their food from the shop.",
                    ],
                    WrongAttemptHint = "Almost — remember the three things from the lesson.",
                    PronunciationAudioUrl = Audio("plants-photosynthesis-correction"),
                },
            },

            // Exercises the 2-answer MCQ format, which the prototype never builds.
            new Lesson
            {
                Id = Ids.LessonPresentTense,
                Slug = "english-present-tense",
                Sequence = 4,
                UnitLabel = "LESSON 4 · ENGLISH",
                Title = "Things we do every day",
                Headline = "We use the present tense for now!",
                Body = "When something happens every day, we use the present tense. "
                     + "We say \"I walk to school\" and \"She walks to school\".",
                FunFact = "With he, she or it we add an s to the verb.",
                FunFactTerm = "present tense",
                Concepts =
                [
                    new Concept("every-day", "EVERY DAY", "🔁", "mint"),
                    new Concept("add-s", "ADD -S", "✏️", "amber"),
                ],
                NarrationAudioUrl = Audio("english-present-tense-narration"),
                ImageUrls = [],
                CreatedAt = now,
                Mcq = new McqItem
                {
                    Format = McqFormat.TwoAnswer,
                    Stem = "Which one is correct?",
                    Options =
                    [
                        new McqOption("She walks to school.", "add-s"),
                        new McqOption("She walk to school.", null),
                    ],
                    CorrectIndex = 0,
                    WrongAnswerHint = "Close — remember what we add after she.",
                },
                MindMap = new MindMapSpec
                {
                    CentreLabel = "PRESENT TENSE",
                    Slots =
                    [
                        new MindMapSlot("every-day", "Every day?"),
                        new MindMapSlot("add-s", "Add -s?"),
                    ],
                    DistractorChips = ["Yesterday", "Tomorrow"],
                    WrongDropHint = "That one doesn't belong here",
                },
                TeachPrompt = new TeachPrompt
                {
                    PromptText = "When do we use the present tense?",
                    Hint = "Tell Buddy: we use it for things we do every day, and we add -s after she, he or it.",
                    ExpectedConceptKeys = ["every-day", "add-s"],
                },
                Correction = new CorrectionItem
                {
                    BuddyWrongUtterance = "She walk to school every day.",
                    CorrectSentence = "She walks to school every day.",
                    DistractorSentences =
                    [
                        "She walking to school every day.",
                        "She walked to school every day.",
                    ],
                    WrongAttemptHint = "Almost — look at the end of the verb.",
                    PronunciationAudioUrl = Audio("english-present-tense-correction"),
                },
            },

            new Lesson
            {
                Id = Ids.LessonSequences,
                Slug = "numbers-sequences",
                Sequence = 5,
                UnitLabel = "LESSON 5 · NUMBERS",
                Title = "Finding the next number",
                Headline = "Number patterns have a rule!",
                Body = "Look at 3, 6, 10, 15. Each jump gets one bigger: 3, then 4, then 5. "
                     + "So the next jump is 6, and the next number is 21.",
                FunFact = "Numbers that grow like this make a triangle shape when you stack them.",
                FunFactTerm = "pattern",
                Concepts =
                [
                    new Concept("gap", "THE GAP", "↔️", "blue"),
                    new Concept("rule", "THE RULE", "🧩", "amber"),
                    new Concept("next", "NEXT NUMBER", "➡️", "mint"),
                ],
                NarrationAudioUrl = Audio("numbers-sequences-narration"),
                ImageUrls = [Image("numbers-sequences-steps")],
                CreatedAt = now,
                Mcq = new McqItem
                {
                    Format = McqFormat.FourAnswer,
                    Stem = "What comes next? 3, 6, 10, 15, ?",
                    Options =
                    [
                        new McqOption("21", "next"),
                        new McqOption("20", null),
                        new McqOption("18", null),
                        new McqOption("25", null),
                    ],
                    CorrectIndex = 0,
                    WrongAnswerHint = "Not quite — check how big each jump is.",
                },
                MindMap = new MindMapSpec
                {
                    CentreLabel = "NUMBER PATTERN",
                    Slots =
                    [
                        new MindMapSlot("gap", "The gap?"),
                        new MindMapSlot("rule", "The rule?"),
                        new MindMapSlot("next", "Next number?"),
                    ],
                    DistractorChips = ["Colour", "Shape"],
                    WrongDropHint = "That one doesn't belong here",
                },
                TeachPrompt = new TeachPrompt
                {
                    PromptText = "How do you find the next number in a pattern?",
                    Hint = "Tell Buddy: look at the gap between the numbers, find the rule, then add it on.",
                    ExpectedConceptKeys = ["gap", "rule", "next"],
                },
                Correction = new CorrectionItem
                {
                    BuddyWrongUtterance = "The next number is 20, because we always add five.",
                    CorrectSentence = "The next number is 21, because each jump gets one bigger.",
                    DistractorSentences =
                    [
                        "The next number is 18, because we always add three.",
                        "The next number is 25, because we always add ten.",
                    ],
                    WrongAttemptHint = "Almost — the jumps are not all the same size.",
                    PronunciationAudioUrl = Audio("numbers-sequences-correction"),
                },
            },
        ];
    }
}
