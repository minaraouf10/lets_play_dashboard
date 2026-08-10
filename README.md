# Let's Play — Impact Dashboard

An impact dashboard for **Let's Play**, an Arabic early-literacy app for young
learners. It reports how many children are learning, how far they get through
each lesson, how accurately they pronounce Arabic letters, and how many come
back — the evidence a programme needs to show a funder that it works.

Built with **Flutter**, using **Clean Architecture** and a **feature-first**
module layout.


---

## Table of contents

- [What it looks like](#what-it-looks-like)
- [Quick start](#quick-start)
- [How the architecture works](#how-the-architecture-works)
- [Walking through one feature](#walking-through-one-feature-end-to-end)
- [Project structure](#project-structure)
- [The dashboard in detail](#the-dashboard-in-detail)
- [Development mode](#development-mode-no-firebase-needed)
- [Firebase setup](#firebase-setup)
- [Testing](#testing)
- [Adding a new feature](#adding-a-new-feature)
- [Known gaps](#known-gaps)

---

## What it looks like

A single scrolling page of ten panels on a 12-column responsive grid:

| Panel | Shows |
| --- | --- |
| 4 KPI cards | Learners, lessons completed, letters mastered, time spent |
| Learning progress | Cumulative lessons, weekly — animated area chart |
| Pronunciation accuracy | Radial gauge, average across "Listen & repeat" |
| Completion rates | One animated track per lesson stage |
| Assessment scores | Average quiz score per letter — animated bar chart |
| Engagement & retention | Weekly actives + Day 1 / 7 / 30 retention |
| Arabic letters mastered | All 28 letters, right-to-left, mastered ones filled |

The visual language is LEGO-brick: every card has two "studs" on its top edge,
and the design uses a cobalt / coral / gold / tangerine / green palette.

A rendered snapshot lives at [`test/goldens/dashboard.png`](test/goldens/dashboard.png).

---

## Quick start

**You do not need Firebase to run this.**

```bash
flutter pub get
flutter run --dart-define=USE_FAKE_BACKEND=true
```

Sign in with **any email and any password** — e.g. `dev@letsplay.test` / `123456`.
The email must merely look like an email, and passwords need 6+ characters on
the register screen. Both rules are enforced by the real use cases, not by the
fake, so validation behaves exactly as it will in production.

To run against real Firebase instead, see [Firebase setup](#firebase-setup).

---

## How the architecture works

### The one rule

**Dependencies point inward.** The `domain` layer is pure Dart — it imports no
Flutter, no Firebase, no Dio. Outer layers depend on it; it depends on nothing.

```
┌─────────────────────────────────────────────────────────┐
│  presentation          Cubit · Page · Widget            │
│      │ calls                                            │
│      ▼                                                  │
│  domain                UseCase · Entity                 │
│                        RepositoryInterface  ◀──┐        │
│                                                │        │
│  data                  RepositoryImpl  ────────┘        │
│                        implements the interface above   │
│                        DataSource · Model               │
└─────────────────────────────────────────────────────────┘
```

The arrow that matters is the bottom one. `data` implements an interface that
`domain` declares, so the dependency runs *upward into* the domain rather than
the domain reaching down into infrastructure. This is what lets the Firebase
SDK be swapped for an in-memory fake without touching a single line of business
logic — which is exactly what `USE_FAKE_BACKEND` does.

### Why this costs more upfront

It genuinely does: a single feature spans three folders and several small files.
The payoff is concentrated in three places:

1. **Testability** — 25 tests run with no emulator, no network, no Firebase
   project. Use cases are plain functions over plain objects.
2. **Swappability** — the fake-backend mode is a one-line change per module.
3. **Blast radius** — a Firestore schema change touches `data/` only. A design
   change touches `presentation/` only.

### Error handling

Errors are values, not exceptions, above the data layer:

```
DataSource   throws AppException          (ServerException, NetworkException…)
     │
Repository   catches → returns Either<Failure, T>
     │
UseCase      passes the Either through
     │
Cubit        result.fold(showError, showData)
```

Nothing above `data/` ever sees a `DioException` or `FirebaseException`. The
translation happens once, in [`core/errors/failure_mapper.dart`](lib/core/errors/failure_mapper.dart),
so adding a new exception type updates every repository at once.

---

## Walking through one feature end to end

Here is what actually happens when the dashboard loads — every file involved,
in order.

**1. The page creates the Cubit and asks it to load**
`presentation/pages/dashboard_page.dart`
```dart
create: (_) => sl<DashboardCubit>()..load(),
```

**2. The Cubit emits `loading`, then calls a use case**
`presentation/cubit/dashboard_cubit.dart`
```dart
emit(state.copyWith(status: DashboardStatus.loading));
final result = await _getSnapshot(DashboardParams(range: target));
```

**3. The use case delegates to the repository interface**
`domain/usecases/get_dashboard_snapshot.dart` — one class, one operation.
It knows only the interface, never the implementation.

**4. The repository decides the read policy**
`data/repositories/dashboard_repository_impl.dart`
```
online?  → fetch, cache it, return
offline? → serve cache; if empty, return NetworkFailure
failed?  → serve cache anyway — stale data beats an error screen
```

**5. The data source talks to Firestore**
`data/datasources/dashboard_remote_data_source.dart` reads one document and
parses it via `DashboardSnapshotModel.fromJson`.

**6. The result flows back as `Either<Failure, DashboardSnapshot>`**
The Cubit folds it into either an error state or a success state, and the UI
rebuilds.

The Cubit depends on **three small use-case classes** — never on Firebase, Dio,
or a repository implementation. That is why
[`dashboard_cubit_test.dart`](test/modules/learning/dashboard_cubit_test.dart)
can cover its whole lifecycle with three mocks and no infrastructure.

---

## Project structure

```
lib/
├── core/                          Shared by every module
│   ├── constants/                 App, API, Firestore paths, dev flags
│   ├── dependency_injection/      get_it container + one module per feature
│   ├── errors/                    Exceptions, Failures, exception→failure map
│   ├── networking/                DioClient + auth/error/logging interceptors
│   ├── routing/                   go_router config + auth-gate redirect
│   ├── services/                  Firebase Auth/Firestore/Storage wrappers
│   ├── theme/                     Colours, typography, dimensions, ThemeData
│   ├── utils/                     UseCase base, formatters, responsive helpers
│   └── widgets/                   BrickCard, ResponsiveGrid, CountUpText…
│
├── modules/
│   ├── authentication/            Sign in, register, password reset
│   ├── learning/                  ← the dashboard lives here
│   ├── games/                     Mini-games per Arabic letter
│   ├── profile/                   Learner profile and progress
│   └── settings/                  Theme, language, sound, notifications
│
├── app.dart                       Root widget: providers, theme, router
├── firebase_options.dart          PLACEHOLDER — regenerate with flutterfire
└── main.dart                      Firebase init → DI → runApp
```

Every module has **exactly three layers**, with the same internal shape:

```
<module>/
├── data/
│   ├── datasources/     Remote (Firestore/Dio), local (cache), and fakes
│   ├── models/          Entity subclasses that add fromJson / toJson
│   └── repositories/    Implementations of the domain's interfaces
├── domain/
│   ├── entities/        Pure business objects — no Flutter, no Firebase
│   ├── repositories/    Abstract contracts the data layer must satisfy
│   └── usecases/        One class per operation
└── presentation/
    ├── cubit/           Cubit + its state (as a `part` file)
    ├── pages/           Route-level screens
    └── widgets/         Screen-specific widgets
```

### Why `core/` holds only shared code

`core/` is infrastructure with no business meaning: HTTP plumbing, theme
tokens, DI wiring, base classes. The moment something encodes a *rule* about
learners or lessons, it belongs in a module's `domain/` instead. Keeping that
line sharp is what stops `core/` becoming a junk drawer.

---

## The dashboard in detail

`modules/learning` contains the dashboard as a complete three-layer feature.

### One aggregate, not ten queries

`DashboardSnapshot` is fetched as a **single object** holding all ten panels'
data. The alternative — one query per panel — would let panels show data from
different reporting windows during a refresh, so the page could display a
90-day KPI above a 30-day chart. One aggregate makes that impossible.

Derived figures (`overallCompletion`, `averageMastery`, `masteredLetterCount`)
are **computed on the entity**, not stored and not calculated in widgets. The UI
cannot drift out of sync with the data it renders.

### Where the visuals live

No charting package is used — every chart is drawn directly with
`CustomPainter`, which keeps the dependency list short and the visual language
entirely under our control.

| Piece | File |
| --- | --- |
| Colours, radii, shadows | [`core/theme/app_colors.dart`](lib/core/theme/app_colors.dart), [`app_dimens.dart`](lib/core/theme/app_dimens.dart) |
| Card surface + brick studs | [`core/widgets/brick_card.dart`](lib/core/widgets/brick_card.dart) |
| 12-column responsive grid | [`core/widgets/responsive_grid.dart`](lib/core/widgets/responsive_grid.dart) |
| Number count-up | [`core/widgets/count_up_text.dart`](lib/core/widgets/count_up_text.dart) |
| Card entrance animation | [`core/widgets/rise_in.dart`](lib/core/widgets/rise_in.dart) |
| Area chart | [`area_chart.dart`](lib/modules/learning/presentation/widgets/area_chart.dart) |
| Bar chart | [`assessment_bar_chart.dart`](lib/modules/learning/presentation/widgets/assessment_bar_chart.dart) |
| Radial gauge | [`accuracy_gauge.dart`](lib/modules/learning/presentation/widgets/accuracy_gauge.dart) |
| Completion tracks | [`stage_completion_list.dart`](lib/modules/learning/presentation/widgets/stage_completion_list.dart) |
| Alphabet grid | [`alphabet_grid.dart`](lib/modules/learning/presentation/widgets/alphabet_grid.dart) |
| Logo | [`lets_play_logo.dart`](lib/modules/learning/presentation/widgets/lets_play_logo.dart) |

Breakpoints (1020px, 560px), the fluid page padding, and the platform's
reduce-motion setting are all covered by
[`responsive_grid_test.dart`](test/core/responsive_grid_test.dart).

### Derived figures, not stored ones

The completion pill reads **77%** — the mean of the six stage values
(92, 81, 77, 84, 69, 58 → 76.83%). It is computed by `DashboardSnapshot`, not
stored, so the headline can never contradict the bars beneath it. The same
holds for average mastery and the mastered-letter count.

### Where the data comes from

The dashboard reads one pre-aggregated document per reporting window:

```
dashboard_snapshots/{last_30_days | last_90_days | this_quarter}
```

**A backend job must write these.** The client performs a single document read
rather than aggregating thousands of lesson events on-device — which would be
slow, expensive, and battery-hostile on the low-end phones this audience uses.

`DashboardRepositoryImpl` caches each snapshot locally with a 6-hour TTL and
falls back to it when a network read fails.

---

## Development mode (no Firebase needed)

`--dart-define=USE_FAKE_BACKEND=true` swaps **only the data sources**. Every
layer above is untouched — which is the architecture paying for itself.

| Module | Real | Fake |
| --- | --- | --- |
| authentication | `AuthRemoteDataSourceImpl` | `FakeAuthDataSource` |
| learning | `DashboardRemoteDataSourceImpl` | `FakeDashboardDataSource` |
| games | `GamesRemoteDataSourceImpl` | `FakeGamesDataSource` |
| profile | `ProfileRemoteDataSourceImpl` | `FakeProfileDataSource` |

In this mode `Firebase.initializeApp` is never called, so the placeholder API
keys never cause a failure. The fake dashboard serves the illustrative sample
dataset, and switching the range chip visibly rescales the totals.

The fake user is created as `UserRole.administrator`, so the dashboard stays
reachable once the router begins enforcing `canViewDashboard`.

**It cannot reach production.** `DevFlags.useFakeBackend` is defined as
`bool.fromEnvironment('USE_FAKE_BACKEND') && !kReleaseMode`, so a release build
ignores the define even if it is passed by mistake.

---

## Firebase setup

`flutterfire configure` writes the client config. You still need to provision
the services:

```bash
dart pub global activate flutterfire_cli
flutterfire configure     # overwrites lib/firebase_options.dart
flutter run
```

Then in the [Firebase Console](https://console.firebase.google.com):

1. **Authentication** → enable *Email/Password*.
2. **Firestore** → create the database. Collections used:
   `users`, `learners`, `lessons`, `lesson_progress`, `assessments`, `games`,
   `game_sessions`, `dashboard_snapshots`.
3. **Storage** → enable it. Prefixes used: `avatars/`, `lesson_media/`,
   `pronunciation_recordings/`.

Every collection and bucket name lives in
[`core/constants/app_constants.dart`](lib/core/constants/app_constants.dart) —
a schema change means editing one file, not searching for string literals.

**Creating your first account:** use the app's own "Sign up" button, or add a
user in the console. New accounts default to `UserRole.learner`; to reach the
dashboard once role enforcement is switched on, set `role` to `administrator`
in `users/{uid}`.

To point the REST client at a real API:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com/v1
```

---

## Tech stack

| Concern | Package | Why |
| --- | --- | --- |
| State management | `flutter_bloc` (Cubit) | Cubit over Bloc — these screens have no complex event streams |
| Dependency injection | `get_it` | Manual registration, one module per feature |
| Navigation | `go_router` | Declarative; the auth gate is a single `redirect` |
| Networking | `dio` | Interceptors for auth, error mapping, logging |
| Auth | `firebase_auth` | Behind an `AuthService` interface |
| Database | `cloud_firestore` | Behind a `FirestoreService` interface |
| Media | `firebase_storage` | Behind a `MediaStorageService` interface |
| Functional errors | `dartz` | `Either<Failure, T>` — errors as values |
| Value equality | `equatable` | Entity and state comparison |
| Local storage | `shared_preferences` | Settings and the dashboard cache |
| Testing | `flutter_test`, `bloc_test`, `mocktail` | |

The three Firebase SDKs sit behind interfaces in `core/services/`
(`AuthService`, `FirestoreService`, `MediaStorageService`), which is what makes
the fake-backend swap possible.

Five files in `data/` do import Firebase types directly — for `Query` builders,
`Timestamp` parsing and `FieldValue.serverTimestamp()`. That is the data
layer's job, so it is allowed. What matters is the boundary that holds: **no
`domain/` or `presentation/` file imports `firebase_*`, `dio`, or any other
infrastructure package.** You can verify it:

```bash
grep -rl "package:firebase_\|package:cloud_firestore\|package:dio" \
  lib/modules/*/domain lib/modules/*/presentation
# returns nothing
```

---

## Testing

```bash
flutter test                                                  # all 25
flutter test --update-goldens test/golden_capture_test.dart   # refresh golden
dart analyze                                                  # static analysis
```

| File | Covers |
| --- | --- |
| `dashboard_cubit_test.dart` | Load, failure, and range-switch state transitions |
| `dashboard_body_test.dart` | Every panel renders from a snapshot |
| `dashboard_widgets_test.dart` | Gauge centring, stage tracks, RTL alphabet order, KPI overflow regression |
| `responsive_grid_test.dart` | Column spans and padding at each breakpoint |
| `fake_backend_test.dart` | Fake auth and dashboard through the *real* repositories |
| `golden_capture_test.dart` | Pixel snapshot of the whole page |
| `widget_test.dart` | KPI card labels and count-up animation |

> Golden images render text with the placeholder `Ahem` font, so words appear as
> solid blocks. That is normal for `flutter test`, not a rendering fault — the
> golden is checking layout, not typography.

---

## Adding a new feature

1. Create `lib/modules/<name>/{data,domain,presentation}` using the shape above.
2. Add `lib/core/dependency_injection/modules/<name>_module.dart` exposing
   `void register<Name>Module(GetIt sl)`.
3. Call it from `_registerFeatures()` in `injection_container.dart`.
4. Add paths to `core/routing/app_routes.dart` and routes to `app_router.dart`.

Adding a feature never requires editing the DI container beyond **one line** —
each module owns its own registration file.

---

## Known gaps

Honest list of what is wired but not finished:

- **`firebase_options.dart` is a placeholder.** Real Firebase needs
  `flutterfire configure`. Until then, use `USE_FAKE_BACKEND`.
- **Role enforcement is not active.** `UserRole.canViewDashboard` exists but the
  router does not check it, so any signed-in user reaches the dashboard.
- **Lesson and game detail screens are placeholders.** The routes, parameters
  and module layers exist; the gameplay does not.
- **Dark theme mirrors light.** The design commits to a single light look, so
  `AppTheme.dark` returns the light scheme rather than an unreviewed guess.
- **Localisation is not wired.** The settings screen switches `AppLocale` and
  the app rebuilds, but there is no ARB translation layer yet — Arabic strings
  are currently inline in widgets.
- **`injectable` is a declared dependency but unused.** DI is registered by
  hand; the package can be removed or adopted for codegen.
- **No backend writer for `dashboard_snapshots`.** The client reads pre-aggregated
  documents that something else must produce.
