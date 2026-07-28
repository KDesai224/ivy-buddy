# IvyBuddy

An English/concept-learning app for children (~6–10) built on a **teach-back**
loop: the child learns something, explains it to a robot companion ("Buddy"),
Buddy gets it wrong on purpose, and the child corrects Buddy.

Flutter client + .NET API + Postgres. See `CLAUDE.md` for the architecture and
M1 scope, `DESIGN.md` for the design spec, `TODO.md` for the build plan.

---

## Local development

Clone to running stack. Four commands.

```sh
docker compose up -d                                   # Postgres + MinIO
./scripts/seed-assets.sh                               # placeholder audio + images
(cd backend && dotnet run --project src/IvyBuddy.Api -- --seed)   # migrate + sample content
flutter run --dart-define-from-file=config/local.json  # the app
```

**Just want the UI?** The prototype screens are entirely hard-coded, so the last
command runs standalone — no Docker, no backend:

```sh
flutter run --dart-define-from-file=config/local.json
```

The API itself starts with:

```sh
cd backend && dotnet run --project src/IvyBuddy.Api
```

That uses the `http` launch profile, which binds `localhost:5080` — the host
`config/local.json` points at — and sets `ASPNETCORE_ENVIRONMENT=Development`.
Without that environment the connection string is empty and the app refuses to
start, so `--no-launch-profile` needs `ASPNETCORE_ENVIRONMENT=Development` set
by hand.

---

## Prerequisites

| Tool | Version used | Notes |
| --- | --- | --- |
| Docker + Compose v2 | — | `docker compose`, not `docker-compose` |
| .NET SDK | 10.0 (LTS) | .NET 9 went out of support in May 2026 |
| Flutter | Dart SDK ^3.12.2 | see `pubspec.yaml` |

`dotnet-ef` is pinned in `backend/dotnet-tools.json`, so it comes from
`dotnet tool restore` rather than a global install.

If `dotnet` isn't on your `PATH`, it is typically installed to `~/.dotnet`:

```sh
export PATH="$HOME/.dotnet:$PATH"
```

---

## The stack

| Service | Where | Credentials |
| --- | --- | --- |
| Postgres 16 | `localhost:5432`, db `ivybuddy_dev` | `dev` / `dev` |
| MinIO S3 API | `localhost:9000`, bucket `ivybuddy-assets` | `dev` / `devdevdev` |
| MinIO console | http://localhost:9001 | `dev` / `devdevdev` |
| .NET Web API | `localhost:5080` | none — auth is not built yet |

MinIO stands in for the production object storage / CDN. The bucket is
anonymous-read so the Flutter client fetches assets by plain URL, exactly as it
will from a CDN. Binaries never enter Postgres; the database stores references.

```sh
docker compose down       # stop, keep data
docker compose down -v    # stop and wipe, forcing a fresh seed
```

---

## Database

Code-first EF Core migrations live in `backend/src/IvyBuddy.Api/Data/Migrations`.

```sh
cd backend
dotnet tool restore
dotnet dotnet-ef migrations add SomeChange --project src/IvyBuddy.Api --output-dir Data/Migrations
dotnet dotnet-ef database update --project src/IvyBuddy.Api
```

`--seed` applies pending migrations first, so `database update` is rarely needed
on its own. Both read the connection string from
`appsettings.Development.json`, which requires `ASPNETCORE_ENVIRONMENT=Development`
(the default under `dotnet run`).

### Seed data

`dotnet run --project src/IvyBuddy.Api -- --seed` is idempotent — it skips if the
database already has content. It writes one parent, two children and three
lessons:

| Slug | MCQ format | Why it exists |
| --- | --- | --- |
| `plants-photosynthesis` | 4-answer | The prototype's lesson, at full fidelity |
| `english-present-tense` | 2-answer | The format the prototype never builds |
| `numbers-sequences` | 4-answer | Third topic, so lists and reports aren't trivial |

Ids are deterministic (`SeedData.Ids`), so client fixtures can hard-code them.
Maya is `22222222-2222-2222-2222-222222222222`.

Everything in it is a placeholder built against the *format spec*, not IvyEdu
content. Replace the words; keep the shapes.

---

## API

Unauthenticated — the shared auth service is phase 3.

```sh
curl "localhost:5080/api/lessons?childId=22222222-2222-2222-2222-222222222222"
curl "localhost:5080/api/lessons/today?childId=22222222-2222-2222-2222-222222222222"
curl "localhost:5080/api/lessons/33333333-3333-3333-3333-333333333331"
```

`/today` currently returns the lowest-numbered lesson. The real rule needs
session history from the Learning Engine (phase 4).

Two deliberate omissions worth knowing about:

- **No OpenAPI document.** `Microsoft.AspNetCore.OpenApi` 10.0.10 resolves
  `Microsoft.OpenApi` 2.2.0, which carries an unpatched high-severity advisory
  (GHSA-v5pm-xwqc-g5wc); the fixed 3.x line does not compile against the
  ASP.NET Core 10 source generator. Re-add the package and
  `AddOpenApi()`/`MapOpenApi()` in `Program.cs` once a patched pairing ships.
- **No HTTPS redirect.** Local dev is plain HTTP so the Flutter client does not
  need a trusted dev certificate. Staging and production terminate TLS at the
  edge.

---

## Flutter

Configuration is per-target JSON in `config/`, passed with
`--dart-define-from-file`. See `config/README.md`.

```sh
flutter run --dart-define-from-file=config/local.json                   # desktop / iOS simulator
flutter run --dart-define-from-file=config/local.android-emulator.json  # Android emulator (10.0.2.2)
```

A physical device needs your machine's LAN address — copy `config/local.json`
and change the host.

The app is landscape-only, locked at boot in `lib/main.dart`. That decision is
still awaiting ratification (TODO.md phase 0).

---

## Checks

```sh
flutter analyze && flutter test
(cd backend && dotnet test)
```

Both run on every pull request via `.github/workflows/ci.yml`.
