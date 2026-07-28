# IvyBuddy — Path to a Functional M1

Derived from `CLAUDE.md` (stack, architecture, M1 scope, working conventions) and `DESIGN.md` (what
the prototype actually implements). Ordered by dependency: **Phase 0 blocks everything**, phases 1–2
block the rest, and the Flutter work in phase 6 can run in parallel once the content contract in
phase 2 is agreed.

**Legend** — `P0` must ship for M1 · `P1` should ship · `P2` nice to have
`🔒` blocked on a decision · `📦` blocked on IvyEdu · `⚡` critical path

---

## Timeline reality check

`CLAUDE.md` sets M1 for **September 2026**. Today is **2026-07-28**. Against ~5–6 weeks, the current
state is: a local stack and a read-only Content Service (phases 1–2), and still no auth, no API
client, no persistence, no audio, no microphone, no Learning Engine, no reporting, and a Flutter app
whose state layer is dead code (`DESIGN.md` §7).

The critical path below (`⚡`) is roughly 12–16 weeks of work for a small team even if IvyEdu content
arrives on time. Options, in the order I'd recommend them:

1. **Move the date.** Most honest fix.
2. **Cut M1 to the core loop only** — lesson → MCQ → teach → correct → XP, with the mind map, the
   parent dashboard, and the correction report deferred. That's roughly halves the backend surface.
3. **Ship the prototype as a demo** against stubbed local content, with the real backend as M1.5.

Worth resolving in the technical scoping session below, since it changes what everything else means.

---

## Phase 0 — Decisions that block work `⚡`

`CLAUDE.md` states no technical scoping session has been held and that the stack choices are "a
reasonable default for a greenfield build, not a finalized architecture decision." These need answers
before anyone writes code against them.

- [ ] **Hold the technical scoping session.** Confirm or replace: Postgres, .NET Web API + EF Core,
      object storage + CDN, and the service split (Auth / Learning Engine / Content / Reporting /
      Notification). `P0` `⚡` — phase 1 has now *built* `CLAUDE.md`'s default (Postgres 16, .NET 10
      Web API, EF Core + Npgsql, MinIO), so this is no longer a free choice: reversing it costs work.
      Note the services are **one Web API project with folders**, not five deployables — easiest thing
      to split later, but it is an unratified decision, not the architecture note taken literally.
- [ ] **Pick a hosting provider.** `CLAUDE.md` says it isn't locked in; this determines the object
      storage flavour, the CDN, CI/CD, and secrets management. `P0` `⚡`
- [ ] **Decide the product language — Vietnamese or English (or both).** The prototype is split down
      the middle: every screen is English, `AppState` is entirely Vietnamese including the rank ladder
      (`Tập sự → Học viên → Chuyên gia → Bạn đồng hành`). If both, i18n has to go in *before* the
      screens get rebuilt, not after. `P0` `🔒` `⚡`
- [ ] **Ratify or reverse landscape-only.** Currently locked in `main.dart:12` on the strength of a
      code comment. It drives every layout in the app. `P0` `🔒`
- [ ] **Confirm the parent experience is a role-gated view of the same app**, per the architecture
      note — not a separate app or CMS. `P0` `🔒`
- [ ] **Agree the M1 cut** (see timeline check above). `P0` `🔒` `⚡`
- [ ] **Get the IvyEdu content contract**: lesson/MCQ/dialogue formats, voice file delivery, and the
      scoring rubric. `CLAUDE.md` says to build against the *format spec*, not finished content — so
      the spec itself is the blocking artifact, not the content. `P0` `📦` `⚡`

---

## Phase 1 — Local dev environment `⚡`

Done. `docs/LOCAL_DEV.md` is the entry point; the whole stack was verified from a wiped volume.

- [x] Add `docker-compose.yml` with the `postgres:16` service exactly as specified in `CLAUDE.md`
      (`ivybuddy_dev` / `dev` / `dev`, port 5432, named `pgdata` volume). `P0` `⚡`
- [x] Add **MinIO** to the compose file as the S3-compatible local stand-in for the asset/CDN layer.
      `P0` — plus a `minio-init` one-shot that creates the `ivybuddy-assets` bucket public-read.
- [x] Scaffold the .NET solution — Web API project, EF Core, `Npgsql.EntityFrameworkCore.PostgreSQL`.
      `P0` `⚡` — `backend/`, targeting **net10.0**; .NET 9 left support in May 2026.
- [x] Set up code-first migrations (`dotnet ef migrations add` / `database update`) and commit the
      initial migration. `P0` `⚡` — `InitialContentModel`; `dotnet-ef` pinned in a local tool manifest.
- [x] Build the **seed path** (`dotnet run --seed`): fake child + parent accounts, sample lessons, MCQ
      items, mind-map specs, and correction items — so Flutter devs aren't blocked on IvyEdu. This is
      called out explicitly in `CLAUDE.md`. `P0` `⚡` — idempotent; 1 parent, 2 children, 3 lessons.
- [x] Seed MinIO with placeholder voice files and lesson images so the audio path can be built and
      tested before real assets land. `P0` — `scripts/seed-assets.sh`; silent WAVs and flat PNGs at
      exactly the URLs `SeedData` references.
- [x] Flutter `.env` / build config for local / staging / prod API base URLs. `P0` — `config/*.json`
      via `--dart-define-from-file`, read through `lib/config/app_config.dart`. Staging and prod point
      at `.invalid` hosts until a provider is chosen.
- [x] Write `docs/LOCAL_DEV.md` — one command from clone to running stack. `P1`
- [x] CI: `flutter analyze` + `flutter test` + `dotnet test` on PR. `P1`

Carried forward from this phase:

- [ ] **Restore the OpenAPI document.** `Microsoft.AspNetCore.OpenApi` 10.0.10 resolves
      `Microsoft.OpenApi` 2.2.0, which has an unpatched high-severity advisory
      (GHSA-v5pm-xwqc-g5wc), and the fixed 3.x line doesn't compile against the ASP.NET Core 10
      source generator. The package and the `AddOpenApi()` / `MapOpenApi()` calls were removed rather
      than shipping the vulnerability. Re-add when a patched pairing exists. `P1`

---

## Phase 2 — Content model & Content Service `⚡`

The prototype hard-wires one lesson's worth of content into eleven widgets. The schema has to
generalise that. Note that the three concepts (sunlight / water / air) are reused across the lesson
chips, the MCQ, the mind map, and the correction answer — that reuse is pedagogically deliberate and
the schema must make it explicit rather than leaving it to content authors to remember.

> **Status: a provisional schema is in place**, in `backend/src/IvyBuddy.Api/Domain/`. It is derived
> from the prototype (`DESIGN.md` §9), not from IvyEdu, so every item below stays `📦` until the
> content contract arrives and the shapes are reconciled. What it buys us is that phase 6 is unblocked
> now: the API serves real payloads with the right structure and the words get replaced later.
>
> The concept spine is enforced, not merely documented — `SeedDataTests` fails the build if an MCQ
> option, mind-map slot or teach prompt references a concept its lesson doesn't declare.

- [x] **Design the lesson content schema**, using `jsonb` for the variable/nested shapes (the stated
      reason Postgres was chosen over SQL Server). Per lesson: `P0` `📦` `⚡`
  - [x] prose body + headline, at a ~6–10-year-old reading level
  - [x] a set of **concept tags** — the shared spine across all four activity types
  - [x] narration audio reference (URL, not a blob) for `TAP TO HEAR BUDDY READ IT`
  - [x] optional lesson image references — Text + Image + Audio only, **no video** per M1 scope
- [x] **MCQ item schema** — stem, options, correct index, per-question wrong-answer hint. Must support
      **both 2-answer and 4-answer (Cambridge YLE) formats** per M1 scope; the prototype only builds
      the 4-answer case. `P0` `📦` — both formats seeded so the renderer has content for each.
- [x] **Mind-map spec schema** — centre node label, N slots each with an accepted concept, plus
      distractor chips (the prototype uses 3 slots + 2 distractors). `P0` `📦`
- [x] **Teach-back prompt schema** — prompt text + hint string. `P0` `📦` — plus
      `ExpectedConceptKeys`, pending the rubric.
- [x] **Correction item schema** — Buddy's deliberately-wrong utterance, the correct sentence,
      distractor sentences, a generic wrong-attempt hint, and a voice file reference for Buddy
      pronouncing the fix. `P0` `📦` `⚡`
- [x] Content Service API: fetch today's lesson, fetch lesson by id, list lessons for a child. `P0` `⚡`
      — read-only and unauthenticated until phase 3. `/today` returns the lowest-numbered lesson,
      which is a placeholder for a rule that needs session history from phase 4.
- [x] Asset upload/reference plumbing to object storage — **binaries stay out of Postgres, references
      only**, per `CLAUDE.md`. `P0` — read path and URL convention only; the *upload* half belongs
      with the authoring endpoints below.
- [ ] **Take `correctIndex` out of the MCQ payload** once the Learning Engine scores answers. The
      client currently grades locally, so the answer key ships to the device. `P1` — blocked on phase 4.
- [ ] Content versioning strategy, so a lesson edit doesn't retroactively break a logged session. `P1`
- [ ] Admin/authoring endpoints for the role-gated CMS view. `P2` — confirm against the M1 cut first.

---

## Phase 3 — Auth service

- [ ] Shared auth service covering **both child and parent accounts**, per the architecture note. `P0` `⚡`
- [ ] Parent↔child account linking (one parent, N children). `P0`
- [ ] Role gating so the parent dashboard is genuinely parent-only. Today the `Parent lock` toggle in
      Settings gates nothing and the dashboard is one tap from the child's tab bar
      (`DESIGN.md` §10.16). `P0`
- [ ] Child-appropriate sign-in — decide whether children authenticate at all or inherit a parent
      session on a shared device. `P0` `🔒`
- [ ] Token storage + refresh in the Flutter client (secure storage, not shared prefs). `P0`
- [ ] Children's-data compliance review — retention, PII minimisation, what the session log may store.
      Non-optional for a children's product, and it constrains the reporting schema. `P0` `🔒`

---

## Phase 4 — Learning Engine `⚡`

This is the service the prototype fakes most heavily. The rules currently live in three places at
once: `CorrectionScreen` local state, `AppState.submitTeachAttempt()`, and nowhere authoritative.

- [ ] **Session lifecycle** — start / advance-stage / complete, so a session survives an app kill
      mid-loop. `P0` `⚡`
- [ ] **Own the 3-trial correction rule** server-side, including the lock state. Currently duplicated
      client-side (`DESIGN.md` §7). `P0` `⚡`
- [ ] **Lock reporting** — a locked round is surfaced to the parent, which is what the UI already
      promises the child in coral text. `P0`
- [ ] **XP award + level/rank rollover** across the **4 ranks** in M1 scope. Must become the single
      source of truth — today Home, Mission Complete, and `AppState` disagree three ways
      (`DESIGN.md` §10.9). `P0` `⚡`
- [ ] **Graduation logic** for rank progression. `P0`
- [ ] **Streak tracking** (Home shows a 🔥 4 streak with nothing behind it). `P1`
- [ ] **Teach-back evaluation.** The prototype does not evaluate the child's spoken explanation at
      all. `AppState`'s own comment flags the intended M1 approach as *rule/keyword matching, not
      open-ended NLU* — confirm that against IvyEdu's scoring rubric before building. `P0` `📦` `🔒` `⚡`
- [ ] MCQ scoring endpoint + attempt logging. `P0`
- [ ] Mind-map completion scoring — decide whether it's assessed at all or is unassessed ritual
      (`DESIGN.md` §10.22). `P1` `🔒`

---

## Phase 5 — Reporting & analytics

Must produce exactly the shapes the two parent screens already render.

- [ ] **Session logging** — the backend-logged correction history that M1 scope lists as a must-have:
      `{topic, timestamp, correctionLoops, passed}` per session. `P0` `⚡`
- [ ] **The four parent-dashboard metrics**: study time, login frequency, lesson-reporting progress,
      mission results. `P0` `⚡`
- [ ] Seven-day study-time series for the weekly bar chart. `P0`
- [ ] Aggregates for the report header: accuracy %, average correction loops per session, sessions
      passed. `P0`
- [ ] Study-time measurement — define what actually counts as study time (foreground time? time in an
      active session?). It's the headline parent metric and it's currently a literal string. `P0` `🔒`

---

## Phase 6 — Flutter client

Can start as soon as phase 2's contract is agreed; doesn't need the backend finished if the API is
mocked against the same schema.

### 6a. Repo & foundations `⚡`

- [x] **Decide the fate of `prototype/app/` vs root `lib/`.** Root `lib/main.dart` is still the
      untouched Flutter counter scaffold; the prototype is the only real UI. Either promote the
      prototype to root or start clean and port screens across. Leaving both is the worst option. `P0` `⚡`
      — **promoted to root.** `lib/`, `assets/` and the test moved across (via `git mv`, so history
      follows); `google_fonts` and `go_router` added to the root `pubspec.yaml`; the prototype's
      duplicate platform scaffolding deleted. `prototype/` now holds only the PRD, design refs and
      screenshots. `flutter analyze` is clean.
- [x] **Fix the failing test.** `test/widget_test.dart` asserts Vietnamese onboarding strings that no
      longer exist — confirmed failing. `P0` — now asserts the English onboarding strings and passes.
- [ ] **Replace or rebuild `AppState`.** It's dead code, in the wrong language, describing a different
      lesson (a number-sequence lesson) than every screen renders. Treat it as a discarded draft, but
      mine it for what the engine needs to track. `P0` `⚡`
- [ ] Pick the real state management approach and apply it consistently — hand-rolled
      `ChangeNotifier` + `InheritedNotifier` is fine for a prototype, less so for a networked app with
      loading and error states. `P0` `🔒`
- [ ] **Adopt `go_router`** — already a declared dependency with zero routes; all navigation is
      `setState` over enums. Needed for deep links, back handling, and auth redirects. `P0`
- [ ] Build the API client layer: typed models matching phase 2, error handling, retry, auth headers.
      `P0` `⚡` — base URLs are wired (`lib/config/app_config.dart`); the client itself is not written.
- [ ] **Persistence** — onboarding currently replays on every launch because nothing is stored. `P0`
- [ ] Loading / empty / error / offline states. The prototype has none; every screen assumes data is
      present and synchronous. `P0`

### 6b. Making the fakes real

- [ ] **Audio playback** — lesson narration, Buddy's pronunciation of the corrected sentence, and
      voice previews on the onboarding voice chips. The lesson's speaker button is currently an empty
      `onTap: () {}`. M1 scope lists pre-recorded voice playback as must-have. `P0` `⚡`
- [ ] **Microphone capture + permissions.** "Hold to speak" is a tap-toggle today, and the waveform is
      a sine function rather than a signal. `P0` `⚡`
- [ ] Wire the waveform to real amplitude. `P1`
- [ ] Make "Hold to speak" an actual press-and-hold gesture, or relabel it. `P1`
- [ ] Upload/stream captured audio to the Learning Engine for evaluation. `P0` `📦`
- [ ] **Buddy's 3-stage evolution** — M1 scope requires three stages; the prototype ships one PNG used
      for every stage, and the `StagePill` text is the only thing that changes. `P0` `📦`
- [ ] **Buddy's emotion antenna**, per M1 scope. Not implemented. `P0` `📦`
- [ ] Make the shape selector (Round / Square / Star) actually change Buddy — currently cosmetic with
      no effect. `P1` `📦`
- [ ] Wire the **`⭐ 12` star pill to real XP.** It's hard-coded on all eleven screens, sitting next to
      a card claiming 120 XP. Most visible number in the app; currently meaningless. `P0`
- [ ] Advance the 5-dash lesson progress strip through the loop — it renders only on the Lesson screen
      at step 0 and never moves. `P1`
- [ ] Replace hard-coded "Maya" and "Good afternoon" with the real child name and time-of-day logic. `P1`
- [ ] Persist Settings — `Save changes` shows a snackbar and saves nothing. `P0`

### 6c. Cleanup carried from `DESIGN.md` §10

- [ ] De-duplicate `_OptionTile` (implemented twice, differently) and `_StatTile` (three files, three
      signatures) into the shared widget library. `P1`
- [ ] Rename the tab enum so `missions`→LESSONS and `buddy`→SETTINGS stop disagreeing with their
      labels. `P2`
- [ ] Use `AppSpacing.screenH` / `cardPad` or delete them — padding is hard-coded per screen today. `P2`
- [ ] Remove the unused `AppColors.darkPanel`. `P2`
- [ ] Add back-navigation within the lesson loop, or confirm forward-only is deliberate. `P1` `🔒`

### 6d. Test coverage

- [ ] Widget tests for the correction loop's trial/lock/solve states. `P1`
- [ ] Widget tests for the MCQ gate (CTA stays disabled until correct). `P1`
- [ ] Widget tests for mind-map drop validation. `P1`
- [ ] Integration test walking the full loop end to end. `P1`
- [ ] Golden tests for the design system, given how much of the brand lives in exact tokens. `P2`

---

## Phase 7 — Notification service

- [ ] Push notification infrastructure. `P1`
- [ ] Daily "come back and teach Buddy" reminder — the Mission Complete screen already promises
      tomorrow's lesson. `P1`
- [ ] Parent notifications for locked rounds and weekly summaries. `P1` — confirm against M1 cut.

---

## Phase 8 — Release readiness

- [ ] Staging environment + deploy pipeline. `P0`
- [ ] Crash reporting + basic product analytics. `P1`
- [ ] App Store / Play Store listings, and the **children's-category compliance review** each store
      requires. Start early; this has historically been a schedule risk. `P0` `⚡`
- [ ] Accessibility pass — tap target sizes, contrast, screen reader labels, text scaling. `P1`
- [ ] Performance pass on low-end Android. `P1`

---

## Scope guardrails

`CLAUDE.md`'s working convention: *check a feature against the M1 scope list before building it —
don't pull M2/M3 items forward without an explicit decision.*

**Explicitly out for M1**: pet-care/nurture, outfits/shop, leaderboard, cinematic effects, advanced
idle/rhythm animations, thinking-ability analysis, parent quests, gift system, parent leveling.

- [ ] **Resolve the closet reward on Mission Complete.** The screen awards "Doctor's stethoscope —
      Added to Buddy's closet", but outfits/shop are M2. Cut it, or keep it as a deliberate teaser
      with the closet itself absent. Needs an explicit decision either way. `P0` `🔒`

## Open pedagogy questions

Not engineering blockers, but they change what gets built. From `DESIGN.md` §10:

- [ ] The mind map labels its own slots (`"Sunlight?"`), which turns recall into matching. Intended?
- [ ] Wrong MCQ answers are currently free and unlogged, while the correction loop enforces 3 trials.
      Should MCQ attempts count into the parent report?
- [ ] **"Locked — this gets reported to your parent."** shown to a 6–10-year-old in coral. Honest, and
      possibly the moment a child decides the app is a snitch. Worth a review.
- [ ] Only the MCQ and the correction loop assess anything. State what the mind map and teach mode are
      *for* in M1, and whether they're scored.
