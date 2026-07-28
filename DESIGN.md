# IvyBuddy — Design Spec (reverse-engineered from the v1 prototype)

This document describes **what the prototype in `prototype/app/` actually does and looks like**, written
up as a design spec so it can be reviewed, argued with, and used as the build target for the real app.

It is a description of the prototype, not a wish list. Where the prototype is a stub, a stand-in, or
inconsistent with `CLAUDE.md` / the PRD, that is called out explicitly in
[§10 Gaps, stubs and open questions](#10-gaps-stubs-and-open-questions).

- **Prototype location**: `prototype/app/` (Flutter, ~3.7k lines of Dart, no backend)
- **Source material**: `prototype/IvyBuddy_M1_PRD.docx`, `prototype/buddy_design.jpg`,
  `prototype/design_inspo.jpg`, `prototype/ivy_3d.png`, and four screenshots dated 2026-07-23
- **Status**: `flutter analyze` clean; one widget test present and **failing** (see §10)
- **Root `lib/main.dart`** is still the untouched Flutter counter scaffold — the real app has not
  started. The prototype is the only implemented UI.

---

## 1. Product intent

IvyBuddy is an English/concept-learning app for children (~6–10) built on a **teach-back** loop: the
child learns something, explains it out loud to a robot companion ("Buddy"), Buddy gets it *wrong on
purpose*, and the child corrects Buddy. Teaching and correcting is the learning mechanic; XP and
Buddy's evolution are the retention mechanic.

The prototype demonstrates one full vertical slice of that loop, end to end, on a single hard-coded
lesson: **Lesson 3 · Plants — "How plants make their food"** (photosynthesis).

**What the prototype is for**: proving the loop reads clearly to a child and to a stakeholder, and
locking the visual language. It is explicitly *not* a client for the Learning Engine / Content
Service — all content and all "AI" behaviour is scripted in-widget.

---

## 2. Platform & orientation

| Decision | Value | Where it lives |
| --- | --- | --- |
| Framework | Flutter, Material 3, `useMaterial3: true` | `lib/theme/app_theme.dart` |
| Orientation | **Landscape only** (`landscapeLeft`, `landscapeRight`), locked at boot | `lib/main.dart:12` |
| Form factors | Phone and tablet, one layout | every screen |
| Breakpoint | `MediaQuery.sizeOf(context).width >= 900` → "tablet" | repeated per screen |
| Packages | `google_fonts`, `cupertino_icons`, `go_router` (declared, **unused**) | `pubspec.yaml` |
| State | Hand-rolled `ChangeNotifier` + `InheritedNotifier` | `lib/state/` |

**Landscape-only is the single most consequential layout decision in the prototype.** Every screen is
a two-column `Row`: Buddy occupies a fixed-width left rail (220–320 px depending on breakpoint), the
content and CTA occupy the flexible right pane. Nothing in the app is designed to work in portrait.

The `isTablet` breakpoint is used only to scale — padding, Buddy height, font sizes, bar-chart height,
card heights. It never changes the layout structure. There is no third size class.

> Note: `CLAUDE.md` flags the Mind Map as "⚠️ needs phone-screen UX confirmation, originally
> tablet-spec'd". The prototype answers this by making *the whole app* landscape, which sidesteps the
> question rather than resolving it. See §10.

---

## 3. Design system

### 3.1 Color tokens (`lib/theme/app_colors.dart`)

Color is semantic and used consistently across every screen. This is the rule the prototype actually
follows:

| Meaning | Token | Hex |
| --- | --- | --- |
| Progress / success indicator | `progressGreen` | `#86C41E` |
| Primary action (CTA button) | `ctaGreen` / `ctaGreenPressed` | `#BFEC6A` / `#A5DE3D` |
| Success surface tint | `mintBg` | `#B2D5B8` |
| Wrong / needs fixing / streak | `coral` | `#ED3524` |
| Hint / almost / reward | `amber` / `amberBg` | `#F3C348` / `#FBF0D6` |
| "Go learn" content action | `skyBlue` | `#4FB7E4` |
| Sky surface tint | `skyBg` | `#E7F8FF` |
| Neutral warm surface | `creamBg` | `#FEF8E0` |
| Text | `ink` / `inkMuted` | `#1F2A24` / `#6B7873` |
| Card surface / hairline | `surface` / `border` | `#FFFFFF` / `#E7EDE9` |

> Updated 2026-07-28 against the latest brand palette. `primaryGreen` has been split into two
> distinct tokens because the source app actually uses two different greens: a punchier
> yellow-green for CTA buttons (with a darker pressed state) and a separate, more saturated green
> reserved for progress bars. `coralBg` and `primaryGreenDark` are dropped for now — no tint/dark
> variant was supplied for the new coral or CTA green; add them once a designer specs one (e.g. a
> ~12% tint of `coral` for `coralBg`).

**Background system** — the app never sits on white. The scaffold background is a warm paper cream
`warmBg #F3ECDD`, overlaid with two large blurred radial glows: peach (`#F6E1CE`, 360 px) bleeding in
from the top-left, and green (`#E6F0DC`, 320 px) from the bottom-left. Both are `IgnorePointer` and
sit behind all content. This is what makes the app read "toy-like" rather than "clinical dashboard".

`darkPanel #16241B` is defined but unused.

### 3.2 Typography (`lib/theme/app_theme.dart`)

Two Google Fonts, strictly divided by job:

- **Fredoka** *(proposed swap, 2026-07-28)* — headlines, titles, eyebrows, button labels. Was
  **Baloo 2**; swapping in Fredoka to match the brand wordmark's chunky, inflated bubble-letter
  look. Fredoka ships as a variable font (Light–Bold), so use SemiBold/Bold for headlines and
  Bold for button labels — heavier weights get closest to the wordmark. Both are free on Google
  Fonts, so this is a drop-in `google_fonts` package swap, no licensing to sort out.
- **Nunito** — all body copy, stat numbers, strong body. Rounded sans with generous line-height.
  Unchanged — it already reads as "bubbly" and pairs cleanly with Fredoka's rounder terminals.

| Style | Font | Size / weight | Used for |
| --- | --- | --- | --- |
| `headline` | Baloo 2 | 26 / w800 | screen title (scaled to 20–24 in the header) |
| `title` | Baloo 2 | 20 / w700 | card titles, questions |
| `eyebrow` | Baloo 2 | 12 / w700, +0.6 tracking | uppercase kickers above titles |
| `body` | Nunito | 15 / w500, 1.45 lh | lesson prose, explanations |
| `bodyStrong` | Nunito | 15 / w800 | answer options, labels |
| `bubble` | Nunito | 16 / w700 | Buddy's speech |
| `statNumber` | Nunito | 18 / w900, tabular figures | metrics (over-ridden per use: 16–30) |
| `statLabel` | Nunito | 11 / w700 | uppercase metric captions |
| `button` | Baloo 2 | 17 / w700 | CTA text |

Uppercase is used deliberately and only for *labels* (eyebrows, stat captions, stage pills, tab
labels) — never for content a child has to read.

### 3.3 Shape & spacing (`lib/theme/app_metrics.dart`)

```
AppRadius.card = 24   AppRadius.chip = 16   AppRadius.pill = 999
AppSpacing.screenH = 20   AppSpacing.cardPad = 22   AppSpacing.ctaHeight = 56
```

Nothing in the app has a sharp corner. The 56 px CTA height is fixed everywhere and is the largest
tap target on screen.

Caveat: `AppSpacing.screenH` and `AppSpacing.cardPad` are **not actually used** — screens hard-code
their padding (`18`/`28` from the breakpoint in `ScreenScaffold`, `EdgeInsets.all(18)` default in
`SoftCard`, and various `12`/`14`/`16` literals inline). The tokens and the code have drifted.

---

## 4. Shared components (`lib/widgets/`)

| Component | File | Description |
| --- | --- | --- |
| `ScreenScaffold` | `app_scaffold.dart` | The frame every screen uses: warm bg + glows, persistent header, body below. Takes `eyebrow`, `title`, `actions`, `starCount`. |
| `LogoMark` | `app_scaffold.dart` | 44 px green gradient rounded-square with a sparkle icon and a green glow shadow. Top-left of every screen. |
| `StarPill` | `app_scaffold.dart` | White pill, amber star + count. Top-right of every screen. **Hard-coded to 12 everywhere** — never wired to XP. |
| `SoftCard` | `app_scaffold.dart` | The default surface: white (or tinted), 24 px radius, hairline border, soft 16 px shadow at +8 y. The "sticker" look. |
| `PillButton` | `pill_button.dart` | The only CTA style. Full-width, 56 px, pill radius. Variants: `green` (primary), `blue` ("go learn"), `coral` (fix/correct), `amberOutline` (secondary), `disabled`. A null `onPressed` forces the disabled look regardless of variant. |
| `BuddyImage` | `buddy_image.dart` | Buddy's on-screen identity: `assets/images/ivy_buddy.png` over a green radial halo, with an elliptical grounding shadow so he reads as standing on the surface. Height is the only parameter. |
| `StagePill` | `buddy_image.dart` | Small white pill under/over Buddy carrying his *current state* as words. Doubles as evolution stage **and** as Buddy's emotional state — see §6. |
| `BottomTabBar` | `bottom_tab_bar.dart` | 52 px white bar, 4 tabs, active tab is a green pill with icon+label **side by side** (landscape-specific; stacked would waste vertical space). |

**Header anatomy** (`ScreenScaffold._Header`), identical on all 11 screens:

```
[LogoMark]  EYEBROW (uppercase, muted)          [...actions]  [⭐ 12]
            Screen title (Baloo 2, 20–24)
```

The `actions` slot is how screens inject context: the lesson-progress dash strip on the lesson
screen, the circular back button on the correction report.

---

## 5. Navigation model

Four persistent tabs, gated by onboarding. `go_router` is a declared dependency but **unused** — all
navigation is `setState` over an enum in `lib/root_shell.dart`.

```mermaid
flowchart TD
    A[App launch] --> B{isOnboarded?}
    B -- no --> O[Onboarding: Create your Buddy]
    O -- Meet Buddy --> H
    B -- yes --> H[HOME · Today's Mission]

    H -- tap lesson card --> L
    subgraph LESSONS tab: the teach-back loop
      L[1 Lesson · read] --> Q[2 Quick check · MCQ]
      Q --> M[3 Mind map · drag & drop]
      M --> T[4 Teach mode · speak]
      T --> C[5 Correction · fix Buddy]
      C --> X[6 Mission complete]
    end
    X -- Continue journey --> H

    H -.tab.-> P[PROGRESS · parent dashboard]
    P -- open report --> R[Learning correction report]
    R -- back --> P
    H -.tab.-> S[SETTINGS · Your Buddy]
```

Mechanics worth knowing:

- `RootShell` holds three pieces of navigation state: `AppTab _tab`, `LessonStage _stage`,
  `bool _showReport`.
- Tab switching resets `_showReport` but **not** `_stage` — leaving the LESSONS tab mid-loop and
  coming back resumes where you were.
- Screen transitions use `AnimatedSwitcher` at 220 ms, keyed on `'$_tab-$_stage-$_showReport'`.
- There is **no back navigation inside the lesson loop**. It is strictly forward-only; the only way
  back is the tab bar.
- The tab enum (`home, missions, buddy, report`) doesn't match the visible labels
  (HOME / LESSONS / PROGRESS / SETTINGS) — `missions` is LESSONS and `buddy` is SETTINGS. Naming
  debt from an earlier IA.

---

## 6. Screen-by-screen spec

All eleven screens share the header and the two-column landscape structure. Below is what each one
adds.

### 6.1 Onboarding — "Create your Buddy"

Mandatory on first run; there is no skip. Naming Buddy is the emotional hook the retention model
depends on.

- **Left rail**: Buddy hero (200 / 300 px) + `StagePill("BUDDY")`.
- **Right pane**, three stacked `SoftCard`s and a CTA:
  1. **NAME YOUR BUDDY** — borderless `TextField`, pre-filled `"Buddy"`, green cursor.
  2. **PICK A VOICE** — three pill chips, each with a play icon: Sunny (amber), Coral (coral),
     Sky (blue). Selected = solid fill, white text; unselected = 12 % tint of the same hue.
  3. **BUDDY'S SHAPE** — three pill chips: Round / Square / Star. Selected = mint fill + 1.5 px
     green border.
  4. **CTA**: `Meet Buddy →` (green). Empty name falls back to `"Buddy"`.

Voice chips do not play audio. Shape selection has no effect on the rendered Buddy — the same PNG is
used regardless. Both are visual placeholders for R01.

### 6.2 Home — "Today's Mission"

Eyebrow is a hard-coded greeting: `Good afternoon, Maya`.

- **Left rail**: `StagePill("STAGE 2 · CRACKED SHELL")` above the Buddy hero (210 / 300 px). This is
  the evolution stage surface.
- **Right pane**:
  - **Level card** (`SoftCard`): eyebrow `LEVEL 2 · SPROUT`, title "XP to next stage", right-aligned
    `120 / 200`, a 10 px green pill progress bar at 60 %, then three tinted stat tiles —
    🔥 **4** STREAK (coral tint), 🏆 **7** MISSIONS (mint), ⚡ **120** XP (mint).
  - **Lesson card**: a solid green tappable card, `LESSON 3 · PLANTS` / "How plants make their food",
    with a 48 px translucent circular play button. This is the only entry point into the loop.

### 6.3 Lesson — "How plants make food"

Header carries a **5-dash progress strip** (`_LessonProgressStrip`, step 0 of 5) in the actions slot.
The five dashes map to the five interactive stages of the loop.

- **Left column (flex 2–3)**, one `SoftCard`:
  - An audio affordance: amber 40 px circle with a speaker icon + `TAP TO HEAR BUDDY READ IT`.
    **The tap handler is empty** — no audio in the prototype.
  - Headline: "Plants are tiny food factories!"
  - Body: three short sentences, deliberately at an ~8-year-old reading level.
  - Three tinted concept chips — ☀️ SUNLIGHT (amber), 💧 WATER (blue), 💨 AIR (mint). These are the
    same three concepts the mind map and the correction answer will use; the repetition is the
    teaching device.
- **Right column (flex 2)**:
  - A coral-tinted **FUN FACT** card introducing the word *photosynthesis* (highlighted in green).
  - CTA: `Quick check →`.

### 6.4 Quick check — MCQ

Cambridge-YLE-style 4-option single-answer. "What do plants use to make their own food?"

- **Left rail**: Buddy + `StagePill("THINKING…")`.
- **Options**: A–D lettered tiles in a circular badge. Answer A is correct.
  - Untouched: white, hairline border, mint badge.
  - Selected correct: mint fill, green 1.5 px border, green badge, ✅ trailing.
  - Selected wrong: coral fill, coral border, coral badge, ❌ trailing, plus a coral hint line —
    *"Not quite — think about what a plant drinks and soaks up."*
- Only one selection is tracked at a time; a wrong pick is not penalised or counted. The child can
  keep tapping until they hit A.
- CTA `Great — now teach Buddy →` stays **disabled until the correct option is selected**. This is
  the gate: you cannot teach Buddy something you haven't understood.

### 6.5 Mind map — "Build the plant-food map"

Full-width (no Buddy rail). Built with Flutter's own `Draggable` / `DragTarget`; no packages.

- **Layout**: a green circular `PHOTOSYNTHESIS` node (110 / 150 px) with three drop slots around it —
  Sunlight above, Water left, Air right. Each empty slot shows its own answer as a ghost prompt
  (`"Sunlight?"`).
- **Tray**: a `SoftCard` at the bottom holding five draggable mint pill chips: Sunlight, Water, Air,
  **Soil**, **Sugar**. The last two are distractors that belong nowhere.
- **Drag feedback**: the dragged chip scales to 1.08 with a drop shadow; the original ghosts out to
  35 % opacity; a placed chip disappears from the tray.
- **Validation is per-slot and strict**: `onWillAcceptWithDetails` only accepts the chip whose label
  matches that slot, so a wrong chip physically cannot be dropped. Dragging a wrong chip *away from*
  a slot triggers a coral hint — *"That one doesn't belong here"* — which auto-clears after 1200 ms.
- CTA reads `Drop all 3 into place` (disabled/grey) and flips to `Great map — continue →` (green)
  once all three slots are filled.

> The slot label is the answer. The puzzle is therefore matching-by-reading, not recall — worth
> deciding whether that's the intended difficulty.

### 6.6 Teach mode — "Teach Buddy out loud"

The heart of the product, and the most heavily simulated screen.

- **Left rail**: Buddy + `StagePill` that flips between `READY` and `LISTENING…`.
- **Right pane**:
  - `SoftCard` with `EXPLAIN TO BUDDY` / "How do plants make their food?" and a **14-bar animated
    waveform**. The bars are driven by a 900 ms repeating `AnimationController`: when listening, each
    bar's height is `base × (0.45 + 0.55·|sin(2πt + 0.85i)|)` and coloured green; when idle they sit
    at 35 % height in border grey.
  - **`Hold to speak`** (green, mic icon) — despite the label this is a **toggle, not a hold
    gesture**; it flips to `Release to finish` on tap. No microphone permission is requested and no
    audio is captured.
  - **`Hint`** (amber outline, auto-width) — reveals an amber callout: *"Tell Buddy: plants use
    sunlight, water and air to make food."*
  - Once the mic has been toggled at least once, a `Done teaching →` CTA appears below.

Nothing the child says is evaluated. Speaking is a ritual, not an assessment, in this build.

### 6.7 Correction — "Buddy's turn"

The PRD's core mechanic: Buddy is confidently wrong, the child fixes him. Eyebrow shows
`Correction · Trial N of 3`.

- Buddy's error, in a **coral** `SoftCard` labelled `BUDDY SAYS`:
  *"Plants make their food from milk and sand."*
- Prompt: "Fix it for Buddy — pick the correct sentence:" over three lettered options. A is correct.
- **Trial mechanics** (max 3):
  - Wrong pick → that tile turns coral with an ✕, trial counter increments, and a coral info line
    appears: *"Almost — remember the three things from the lesson."*
  - Third wrong pick → **locked**. Options become non-tappable, the correct answer is revealed in
    green, distractors dim to 55 %, and a coral lock line states plainly:
    **"Locked — this gets reported to your parent."**
  - Correct pick at any point → **solved**. A mint `BUDDY PRONOUNCES` card appears with a speaker
    icon and Buddy repeating the corrected sentence: *"Plants make their food from sunlight, water
    and air!"* (visual only — no audio).
- `StagePill` tracks Buddy's emotion: `DID I GET IT?` → `OOPS!` → `YAY!`
- CTA is coral `Fix for Buddy` (disabled) until resolved, then green `Nice fix — continue →`.
  **Both solved *and* locked advance** — running out of trials is logged, not a dead end.

### 6.8 Mission complete — "Buddy gets it!"

- Buddy + `StagePill("I GOT IT, MASTER!")`.
- Three reward tiles: **+120** XP EARNED (mint), **LV.03** SPROUT (amber), **1** ITEM UNLOCKED (coral).
- An `UNLOCKED` card: 🩺 "Doctor's stethoscope — Added to Buddy's closet".
- A cream `WHAT'S NEXT` card seeding tomorrow's return: *"Come back tomorrow to teach Buddy about the
  water cycle."*
- CTA `Continue journey →` resets `_stage` to `lesson` and returns to HOME.

> The closet/outfit reward is **M2 scope** per `CLAUDE.md` ("outfits/shop" is explicitly out for M1).
> The prototype shows it anyway. Decide whether it stays as a teaser or comes out.

### 6.9 Progress — "Maya's progress" (parent dashboard)

Full-width, no Buddy. This is the parent-facing surface, reachable from the child's own tab bar with
no lock in front of it (a `Parent lock` toggle exists in Settings but gates nothing).

- **Four metric cards**, matching the PRD's four must-ship metrics: ⏱ 42m STUDY TIME · TODAY,
  🔑 6 LOGINS · THIS WEEK, 📖 3/5 LESSONS · REPORTED, 🏆 7 MISSIONS · COMPLETED.
- **Weekly bar chart**: seven 14 px green bars (M–S), heights normalised to the week's max; the
  lowest day is drawn in pale mint instead of green so the weak day stands out. Max bar height is
  clamped (62 px phone / 90 px tablet) so the fixed-height card can't overflow.
- **Report entry card**: solid green, "Learning correction report — see correct/incorrect history and
  how many correction loops per session."

### 6.10 Learning correction report

Reached from Progress; a circular back button is injected into the header `actions`, and a second
`← Back to progress` button sits at the bottom.

- Three summary tiles: **86 %** ACCURACY, **1.0** AVG LOOPS/SESSION, **3/3** SESSIONS PASSED.
- `RECENT SESSIONS` — one `SoftCard` row per session with topic, relative date, a colour-coded
  correction-loop pill, and a pass mark:

  | Topic | When | Loops | Pill colour |
  | --- | --- | --- | --- |
  | Plants · Photosynthesis | Today | 1 | amber |
  | English · Present tense | Yesterday | 0 | mint |
  | Numbers · Sequences | 2 days ago | 2 | coral |

  The colour rule is `0 → mint, 1 → amber, 2+ → coral`. More corrections needed = warmer colour.

### 6.11 Settings — "Your Buddy"

Doubles as post-onboarding Buddy customisation. Same name / voice / shape cards as onboarding (with
the `StagePill` live-updating to whatever name is typed), plus a preferences card with three
switches: **Sound effects** (on), **Background music** (off), **Parent lock** (on). `Save changes`
shows a `Saved!` snackbar and persists nothing.

---

## 7. State model (`lib/state/`)

`AppState extends ChangeNotifier`, exposed through `AppStateScope extends InheritedNotifier<AppState>`,
created once in `_IvyBuddyAppState`. In-memory only — nothing is persisted, so every relaunch replays
onboarding.

`AppState` models the loop properly, and more thoroughly than the UI uses:

- **Onboarding**: `buddyName`, `voiceLabel`, `isOnboarded`
- **Leveling**: `level`, `xp`, `xpToNextLevel`, `rank`, and a four-rung rank ladder
  (`Tập sự → Học viên → Chuyên gia → Bạn đồng hành`) matching the PRD's four ranks
- **Mission**: a three-step checklist (watch → mini-check → teach) with per-step `done` flags
- **Teach-back**: `attempts`, `maxTrials = 3`, `trialNumber`, `isLocked`, and
  `submitTeachAttempt()` — a scripted evaluator standing in for the Learning Engine that always walks
  *almost → correct*
- **Rewards**: `_awardMissionRewards()` grants 120 XP and rolls level/rank over on overflow
- **Reporting**: study time, login frequency, lesson progress, mission results, and a session log

### The important discrepancy

**Only `isOnboarded` / `completeOnboarding()` are actually consumed by the UI.** Every other field is
dead. Each screen re-declares its own content and its own trial/selection state locally:

- `CorrectionScreen` keeps its own `trial` / `solved` / `locked` and its own 3-trial rule, ignoring
  `AppState.submitTeachAttempt()`.
- `HomeScreen` prints `120 / 200` and `LEVEL 2 · SPROUT` as string literals; `AppState` says level 2,
  840/1000 XP, rank *Học viên*.
- `MissionCompleteScreen` prints `+120` / `LV.03`; `AppState.lastXpAwarded` is never read.
- `SettingsScreen` never writes the name back to `AppState`.

**And the two halves are in different languages.** `AppState` is entirely Vietnamese and describes a
*different lesson* — a number-sequence lesson (`3, 6, 10, 15, ?`) with a video, Vietnamese MCQ
options, and Vietnamese Buddy dialogue. Every screen is English and describes the *plants* lesson.
The prototype was clearly retargeted at some point and the state layer was left behind.

**Consequence for the real build**: treat `AppState` as a discarded first draft, not as the data
model. It is, however, the closest thing in the repo to a statement of what the *engine* needs to
track, and §9 uses it that way.

---

## 8. Interaction & motion inventory

| Behaviour | Spec | Where |
| --- | --- | --- |
| Screen transition | `AnimatedSwitcher`, 220 ms | `root_shell.dart` |
| Waveform | 900 ms repeating controller, per-bar phase offset `0.85i` | `teach_mode_screen.dart` |
| Drag feedback | 1.08 scale + shadow; source ghosts to 35 % | `mind_map_screen.dart` |
| Transient hint | 1200 ms auto-dismiss, guarded on `mounted` and unchanged text | `mind_map_screen.dart` |
| Ripple | `InkRipple`, green at 12 % alpha, no highlight colour | `app_theme.dart` |
| Card elevation | `cardEdge` at 10 % alpha, 16 px blur, +8 y offset | `SoftCard` |
| Progress bar | 10 px, pill-clipped, green on border-grey | `home_screen.dart` |

There are no cinematic effects, no idle animation on Buddy, and no celebratory motion on Mission
Complete — consistent with `CLAUDE.md` deferring those to M2.

**Disabled-CTA-as-instruction** is the prototype's main pedagogical UI pattern and appears three
times: the Quick Check CTA won't enable until the answer is right, the Mind Map CTA *relabels itself
into an instruction* ("Drop all 3 into place"), and the Correction CTA stays coral until the fix
lands. The child is never allowed to skip forward past a step they haven't done.

---

## 9. What the real build needs behind this UI

Derived from what the prototype fakes. Cross-referenced with the architecture in `CLAUDE.md`
(Flutter → Auth → Learning Engine → Content Service → Reporting → Notifications, Postgres + object
storage).

**Content Service** must supply, per lesson:
- lesson prose + headline, and a set of "concept" tags (the three chips) reused across the MCQ, the
  mind map and the correction answer — the prototype hard-wires this reuse, so the content schema has
  to make it explicit
- a narration audio URL for the lesson body (`TAP TO HEAR BUDDY READ IT`)
- an MCQ item: stem, 2 or 4 options, correct index, and a per-question wrong-answer hint string
- a mind-map spec: centre node label, N slots each with an accepted concept, plus distractor chips
- a teach-back prompt and a hint string
- a correction item: **Buddy's deliberately wrong utterance**, the correct sentence, distractor
  sentences, a generic wrong-attempt hint, and a voice file for Buddy pronouncing the fix

**Learning Engine** must own what the screens currently fake locally:
- the 3-trial rule and trial counter (currently duplicated in `CorrectionScreen` *and* `AppState`)
- the lock state and the fact that a lock is reported to the parent
- XP award, level/rank rollover across the four ranks, streak
- evaluation of the child's spoken teach-back — the prototype does not evaluate it at all, and
  `AppState`'s comment flags this as an open item ("rule/keyword matching for M1, not open-ended NLU")

**Reporting** must produce the exact shapes the two parent screens render: four headline metrics,
seven-day study-time series, and a per-session row of `{topic, timestamp, correctionLoops, passed}`
plus accuracy and average-loops aggregates.

**Client-side**, still missing entirely: audio playback, microphone capture and permissions,
persistence (onboarding replays on every launch), auth, any network layer, and routing
(`go_router` is a dependency with no routes).

---

## 10. Gaps, stubs and open questions

### Known stubs — intentional, prototype-appropriate
1. No audio anywhere. The lesson speaker button has an empty `onTap: () {}`; voice chips don't
   preview; `BUDDY PRONOUNCES` is a static card.
2. No microphone. "Hold to speak" is a tap-toggle; the waveform is a sine function, not a signal.
3. No evaluation of the child's spoken explanation.
4. Nothing persists; no backend; no auth.
5. Buddy's shape selector doesn't change Buddy — one PNG for all three options and all evolution
   stages.

### Defects and debt to fix before this becomes the real app
6. **The one test fails.** `test/widget_test.dart` asserts the Vietnamese strings
   `'Tạo IvyBuddy đầu tiên'` and `'Bắt đầu huấn luyện'`, which no longer exist in the English
   onboarding screen. Confirmed failing; `flutter analyze` is clean.
7. **`AppState` is dead, Vietnamese, and describes a different lesson** than the UI (§7). Decide the
   product language, then either rebuild the state layer against the UI or vice versa.
8. **`StarPill` is hard-coded to 12** on all eleven screens, sitting next to a Home card claiming 120
   XP. The most visible number in the app is meaningless.
9. **The XP numbers disagree**: Home shows Level 2 / 120 of 200 / SPROUT; Mission Complete awards
   +120 and jumps to LV.03; `AppState` says level 2 / 840 of 1000 / *Học viên*. Three sources of truth.
10. `_LessonProgressStrip` is only rendered on the Lesson screen (step 0 of 5) and never advances —
    the child gets no sense of progress through the five-stage loop.
11. Tab enum names (`missions`, `buddy`) don't match their labels (LESSONS, SETTINGS).
12. `AppSpacing.screenH` / `cardPad` tokens are unused; padding is hard-coded per screen.
13. `go_router` is declared and unused; `AppColors.darkPanel` is unused.
14. `_OptionTile` is implemented twice, differently, in `quick_check_screen.dart` and
    `correction_screen.dart`; `_StatTile` exists in three files with three signatures. First
    candidates for the shared widget library.
15. Hard-coded child name "Maya" and greeting "Good afternoon" (no time-of-day logic).
16. The `Parent lock` toggle gates nothing — the parent dashboard is one tap away for the child.

### Design decisions that need a human
17. **Landscape-only.** Locked at boot with a comment citing PM direction. It's the right call for the
    mind map and the two-column Buddy layout, but it means the app never works the way a child
    normally holds a phone. This deserves an explicit, recorded decision rather than a line in
    `main.dart`. It also supersedes — without answering — the phone-UX concern `CLAUDE.md` raises
    about the mind map.
18. **The mind map labels its own slots** ("Sunlight?"), reducing recall to matching. Intended?
19. **Wrong MCQ answers are free.** The Quick Check lets the child tap wrong options indefinitely with
    no cost and no logging, while the Correction screen enforces 3 trials. Should the MCQ count
    attempts into the parent report too?
20. **"Locked — this gets reported to your parent."** Shown to a 6–10-year-old in coral. It's honest,
    and it may also be the moment a child decides the app is a snitch. Worth a pedagogy review.
21. **The closet/outfit reward on Mission Complete is M2 scope** per `CLAUDE.md`. Teaser or cut?
22. Only the correction loop and the MCQ actually assess anything. The mind map and teach mode are
    unassessed ritual — fine for a prototype, but M1 needs to state what each stage is *for*.
