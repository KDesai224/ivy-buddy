# IvyBuddy — Project Context (First Draft)

Orientation file for Claude / contributors working in this repo. IvyBuddy is an English-learning mobile app for children built around a "teach-back" AI companion (Buddy) who the child corrects. Full M1 requirements breakdown lives in `docs/M1_REQUIREMENTS.md` (or wherever the earlier CLAUDE.md content gets moved) — this file is the engineering entry point.

## Tech stack

- **Frontend**: Flutter (single codebase for iOS + Android child app; parent app/CMS may be the same app with a role-gated UI, per current architecture — no separate CMS product planned)
- **Backend**: .NET (Web API), EF Core for data access
- **Database**: PostgreSQL
  - Chosen over SQL Server for `jsonb` support (lessons/MCQ/dialogue content have variable, nested shapes) and to stay cloud-agnostic since hosting provider isn't locked in yet
- **Asset storage**: object storage (S3-compatible / CDN) for voice files and images — binaries stay out of Postgres, referenced by URL
- **Auth**: shared auth service for child + parent accounts (see architecture notes below)

## Local dev environment

**Database (Docker Compose):**
```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_DB: ivybuddy_dev
      POSTGRES_USER: dev
      POSTGRES_PASSWORD: dev
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data
volumes:
  pgdata:
```

**Backend**:
- EF Core + `Npgsql.EntityFrameworkCore.PostgreSQL`
- Code-first migrations (`dotnet ef migrations add ...`, `dotnet ef database update`)
- Seed script/`dotnet run --seed` for fake accounts, sample lessons, and MCQ items, so Flutter devs aren't blocked waiting on real IvyEdu content
- Local object storage stand-in: MinIO (S3-compatible), matches production asset/CDN layer

**Frontend**:
- Flutter app points at local .NET API via `.env`/build config for local vs staging vs prod
- Mock/stub IvyEdu-sourced content (lessons, MCQ bank, voice files) until real content lands — build against the *format spec*, not finished content

## Architecture (high level)

Client (Flutter: child app + parent/admin role) → Auth Service → Learning Engine API (teach-back logic, correction loop, XP) → Content Service (lessons, MCQ bank) → Reporting/Analytics Service → Notification Service, backed by Postgres + object storage/CDN.

External dependency: **IvyEdu** supplies academic content, question bank, voice files, and the scoring rubric into the Content Service — not built by this team.

## M1 (MVP) scope — target: September 2026

Core loop and must-have features only. See full breakdown with effort estimates and dependencies in the M1 requirements doc. Summary of what's in scope for this first draft:

- 2D Buddy character (shape, emotion antenna, 3-stage evolution, "toddler" personality, pre-recorded voice playback)
- Teach-back core loop: view lesson → teach Buddy → correction loop (max 3 trials) → XP
- Content delivery: Text + Image + Audio only (no video)
- MCQ engine (2-answer and 4-answer/Cambridge YLE format)
- Drag-and-drop Mind Map (⚠️ needs phone-screen UX confirmation, originally tablet-spec'd)
- Leveling & graduation (4 ranks)
- Parent dashboard (study time, login frequency, lesson-reporting progress, mission results)
- Learning correction report (backend-logged session history)

**Explicitly out of scope for this draft** (M2+): pet-care/nurture, outfits/shop, leaderboard, cinematic effects, advanced idle/rhythm animations, thinking-ability analysis, parent quests, gift system, parent leveling.

## Working conventions

- Check a feature against the M1 scope list before building it — don't pull M2/M3 items forward without an explicit decision.
- Features with IvyEdu-supplied content ("Partial" scope) — build the engine/renderer/playback only; stub the content.
- Keep binary assets out of Postgres; store references only.
- No technical scoping session has been held yet — stack choices here (Postgres, Docker Compose setup) are a reasonable default for a greenfield build, not a finalized architecture decision. Flag if requirements change.
