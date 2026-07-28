using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace IvyBuddy.Api.Data.Migrations
{
    /// <inheritdoc />
    public partial class InitialContentModel : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Lessons",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    Slug = table.Column<string>(type: "character varying(80)", maxLength: 80, nullable: false),
                    Sequence = table.Column<int>(type: "integer", nullable: false),
                    UnitLabel = table.Column<string>(type: "text", nullable: false),
                    Title = table.Column<string>(type: "text", nullable: false),
                    Headline = table.Column<string>(type: "text", nullable: false),
                    Body = table.Column<string>(type: "text", nullable: false),
                    FunFact = table.Column<string>(type: "text", nullable: true),
                    FunFactTerm = table.Column<string>(type: "text", nullable: true),
                    Concepts = table.Column<string>(type: "jsonb", nullable: false),
                    NarrationAudioUrl = table.Column<string>(type: "text", nullable: true),
                    ImageUrls = table.Column<string>(type: "jsonb", nullable: false),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Lessons", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "ParentAccounts",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    Email = table.Column<string>(type: "character varying(320)", maxLength: 320, nullable: false),
                    DisplayName = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ParentAccounts", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "CorrectionItems",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    LessonId = table.Column<Guid>(type: "uuid", nullable: false),
                    BuddyWrongUtterance = table.Column<string>(type: "text", nullable: false),
                    CorrectSentence = table.Column<string>(type: "text", nullable: false),
                    DistractorSentences = table.Column<string>(type: "jsonb", nullable: false),
                    WrongAttemptHint = table.Column<string>(type: "text", nullable: false),
                    PronunciationAudioUrl = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CorrectionItems", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CorrectionItems_Lessons_LessonId",
                        column: x => x.LessonId,
                        principalTable: "Lessons",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "McqItems",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    LessonId = table.Column<Guid>(type: "uuid", nullable: false),
                    Format = table.Column<int>(type: "integer", nullable: false),
                    Stem = table.Column<string>(type: "text", nullable: false),
                    Options = table.Column<string>(type: "jsonb", nullable: false),
                    CorrectIndex = table.Column<int>(type: "integer", nullable: false),
                    WrongAnswerHint = table.Column<string>(type: "text", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_McqItems", x => x.Id);
                    table.ForeignKey(
                        name: "FK_McqItems_Lessons_LessonId",
                        column: x => x.LessonId,
                        principalTable: "Lessons",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "MindMapSpecs",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    LessonId = table.Column<Guid>(type: "uuid", nullable: false),
                    CentreLabel = table.Column<string>(type: "text", nullable: false),
                    Slots = table.Column<string>(type: "jsonb", nullable: false),
                    DistractorChips = table.Column<string>(type: "jsonb", nullable: false),
                    WrongDropHint = table.Column<string>(type: "text", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MindMapSpecs", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MindMapSpecs_Lessons_LessonId",
                        column: x => x.LessonId,
                        principalTable: "Lessons",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "TeachPrompts",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    LessonId = table.Column<Guid>(type: "uuid", nullable: false),
                    PromptText = table.Column<string>(type: "text", nullable: false),
                    Hint = table.Column<string>(type: "text", nullable: false),
                    ExpectedConceptKeys = table.Column<string>(type: "jsonb", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TeachPrompts", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TeachPrompts_Lessons_LessonId",
                        column: x => x.LessonId,
                        principalTable: "Lessons",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "ChildProfiles",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    ParentAccountId = table.Column<Guid>(type: "uuid", nullable: false),
                    DisplayName = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                    BuddyName = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    BuddyVoice = table.Column<string>(type: "character varying(30)", maxLength: 30, nullable: false),
                    BuddyShape = table.Column<string>(type: "character varying(30)", maxLength: 30, nullable: false),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    Xp = table.Column<int>(type: "integer", nullable: false),
                    RankIndex = table.Column<int>(type: "integer", nullable: false),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ChildProfiles", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ChildProfiles_ParentAccounts_ParentAccountId",
                        column: x => x.ParentAccountId,
                        principalTable: "ParentAccounts",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_ChildProfiles_ParentAccountId",
                table: "ChildProfiles",
                column: "ParentAccountId");

            migrationBuilder.CreateIndex(
                name: "IX_CorrectionItems_LessonId",
                table: "CorrectionItems",
                column: "LessonId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Lessons_Sequence",
                table: "Lessons",
                column: "Sequence");

            migrationBuilder.CreateIndex(
                name: "IX_Lessons_Slug",
                table: "Lessons",
                column: "Slug",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_McqItems_LessonId",
                table: "McqItems",
                column: "LessonId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_MindMapSpecs_LessonId",
                table: "MindMapSpecs",
                column: "LessonId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_ParentAccounts_Email",
                table: "ParentAccounts",
                column: "Email",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_TeachPrompts_LessonId",
                table: "TeachPrompts",
                column: "LessonId",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "ChildProfiles");

            migrationBuilder.DropTable(
                name: "CorrectionItems");

            migrationBuilder.DropTable(
                name: "McqItems");

            migrationBuilder.DropTable(
                name: "MindMapSpecs");

            migrationBuilder.DropTable(
                name: "TeachPrompts");

            migrationBuilder.DropTable(
                name: "ParentAccounts");

            migrationBuilder.DropTable(
                name: "Lessons");
        }
    }
}
