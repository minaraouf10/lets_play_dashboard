# Let's Play — Impact Dashboard

Arabic early-literacy impact dashboard, built as an enterprise-grade Flutter
application using **Clean Architecture** with a **feature-first** module layout.

The dashboard UI is a direct conversion of the original HTML/CSS/SVG mock:
every colour, radius, shadow, font size and animation timing is ported into
Dart design tokens, and the SVG charts are re-drawn with `CustomPainter`.

---

## Getting started

### Run now, without Firebase

```bash
flutter pub get
flutter run --dart-define=USE_FAKE_BACKEND=true
```

**Sign in with any email and any password** (e.g. `dev@letsplay.test` / `123456`).
The email just has to look like an email — the `SignIn` use case still validates
its format — and the password needs 6+ characters on the register screen.

In this mode Firebase is never initialised. Authentication, the dashboard,
games and profile are all served from in-memory fakes, and the dashboard shows
the illustrative sample dataset from the design mock.

### Run against real Firebase

```bash
flutter pub get

# REQUIRED — generates lib/firebase_options.dart and the native config
dart pub global activate flutterfire_cli
flutterfire configure

flutter run
```

> Without `--dart-define=USE_FAKE_BACKEND=true`, the app will not start until
> `flutterfire configure` has been run — `lib/firebase_options.dart` ships with
> `REPLACE_WITH_…` placeholders. See [Firebase setup](#firebase-setup).

### Verify

```bash
dart analyze          # static analysis
flutter test          # 25 tests
flutter build web     # full compile
```

---

## Development mode (`USE_FAKE_BACKEND`)

The flag swaps **only the data sources**; every layer above is untouched, which
is what makes the swap a one-line change per module.

| Module | Real | Fake |
| --- | --- | --- |
| authentication | `AuthRemoteDataSourceImpl` | `FakeAuthDataSource` |
| learning | `DashboardRemoteDataSourceImpl` | `FakeDashboardDataSource` |
| games | `GamesRemoteDataSourceImpl` | `FakeGamesDataSource` |
| profile | `ProfileRemoteDataSourceImpl` | `FakeProfileDataSource` |

The fake user is created as `UserRole.administrator`, so the dashboard stays
reachable once the router begins enforcing `canViewDashboard`.

**It cannot leak into production.** `DevFlags.useFakeBackend` is
`bool.fromEnvironment('USE_FAKE_BACKEND') && !kReleaseMode`, so a release build
ignores the define even if it is passed. `flutter build apk --release` always
uses Firebase.

---

## Architecture

Dependencies point **inward**. `domain` knows nothing about `data` or
`presentation`; `data` implements contracts the domain declares.

```
presentation  ──uses──▶  domain  ◀──implements──  data
   (Cubit)              (UseCase,                (Repository impl,
                     Repository iface,            DataSource, Model)
                        Entity)
```

| Layer | Contains | May depend on |
| --- | --- | --- |
| `domain` | Entities, repository interfaces, use cases | Nothing (pure Dart) |
| `data` | Models, data sources, repository implementations | `domain`, `core` |
| `presentation` | Cubits, pages, widgets | `domain`, `core` |

**Error handling.** Data sources throw `AppException`. Repositories catch them
at the boundary and return `Either<Failure, T>`. Nothing above the data layer
ever sees a `DioException` or `FirebaseException`.

---

## Project structure

```
lib/
├── core/
│   ├── constants/            App, API, Firestore path, storage-key constants
│   ├── dependency_injection/ get_it container + one module per feature
│   ├── errors/               Exceptions, Failures, shared exception→failure map
│   ├── networking/           DioClient + auth/error/logging interceptors
│   ├── routing/              go_router config, route names, auth-gate redirect
│   ├── services/             Firebase Auth/Firestore/Storage + local storage
│   ├── theme/                Colours, typography, dimensions, ThemeData
│   ├── utils/                UseCase base, formatters, responsive helpers
│   └── widgets/              BrickCard, ResponsiveGrid, CountUpText, RiseIn…
│
├── modules/
│   ├── authentication/  data · domain · presentation
│   ├── learning/        data · domain · presentation   ← the dashboard
│   ├── games/           data · domain · presentation
│   ├── profile/         data · domain · presentation
│   └── settings/        data · domain · presentation
│
├── app.dart              Root widget (providers, theme, router)
├── firebase_options.dart PLACEHOLDER — regenerate with flutterfire
└── main.dart             Firebase init → DI → runApp
```

Every module has exactly three layers, each with the same internal shape:

```
<module>/
├── data/
│   ├── datasources/     Remote (Firestore/Dio) and local (cache) sources
│   ├── models/          Entity subclasses with fromJson / toJson
│   └── repositories/    Repository implementations
├── domain/
│   ├── entities/        Framework-free business objects
│   ├── repositories/    Abstract contracts
│   └── usecases/        One class, one operation
└── presentation/
    ├── cubit/           Cubit + state (as a `part`)
    ├── pages/           Route-level screens
    └── widgets/         Screen-specific widgets
```

### Adding a feature

1. Create `lib/modules/<name>/{data,domain,presentation}` using the shape above.
2. Add `lib/core/dependency_injection/modules/<name>_module.dart` exposing
   `void register<Name>Module(GetIt sl)`.
3. Call it from `_registerFeatures()` in `injection_container.dart`.
4. Add routes to `core/routing/app_routes.dart` and `app_router.dart`.

---

## Tech stack

| Concern | Package |
| --- | --- |
| State management | `flutter_bloc` (Cubit) |
| Dependency injection | `get_it` (manual registration, one module per feature) |
| Navigation | `go_router` with an auth-gate redirect |
| Networking | `dio` + auth / error / logging interceptors |
| Auth | `firebase_auth` |
| Database | `cloud_firestore` |
| Media | `firebase_storage` |
| Functional errors | `dartz` (`Either<Failure, T>`) |
| Value equality | `equatable` |
| Local storage | `shared_preferences` |
| Testing | `flutter_test`, `bloc_test`, `mocktail` |

---

## The dashboard

`modules/learning` holds the converted dashboard as a complete three-layer
feature. `DashboardSnapshot` is fetched as a single aggregate so no two panels
can ever show data from different reporting windows.

### HTML → Flutter mapping

| Source | Flutter |
| --- | --- |
| `:root` CSS custom properties | `core/theme/app_colors.dart`, `app_dimens.dart` |
| `.card` + `.studs` | `core/widgets/brick_card.dart` |
| `.grid` / `.col-*` + media queries | `core/widgets/responsive_grid.dart` |
| `countUp()` | `core/widgets/count_up_text.dart` |
| `.rise` → `.rise.in` | `core/widgets/rise_in.dart` |
| `area()` (SVG) | `presentation/widgets/area_chart.dart` |
| `bars()` (SVG) | `presentation/widgets/assessment_bar_chart.dart` |
| `gauge()` (SVG) | `presentation/widgets/accuracy_gauge.dart` |
| `.stages` / `.track` / `.fill` | `presentation/widgets/stage_completion_list.dart` |
| `.alpha` / `.tile` | `presentation/widgets/alphabet_grid.dart` |
| Inline logo SVG | `presentation/widgets/lets_play_logo.dart` |

Breakpoints (`1020px`, `560px`), the `clamp(14px, 3vw, 34px)` page padding, and
`prefers-reduced-motion` are all reproduced and covered by tests.

**One intentional difference:** the mock hard-codes `74% overall` in the
completion-rates pill, but the mean of its own six stage values is `76.83%`.
The entity derives the figure rather than hard-coding it, so the app shows
`77%`.

### Data source

The dashboard reads one pre-aggregated document per reporting window:

```
dashboard_snapshots/{last_30_days | last_90_days | this_quarter}
```

A backend job should write these; the client performs a single document read
instead of aggregating events on-device. `DashboardRepositoryImpl` caches each
snapshot locally (6-hour TTL) and falls back to it when the network read fails,
so stale data is preferred over an error screen.

---

## Firebase setup

`flutterfire configure` handles the client config. You still need to enable the
services and set the schema up:

1. **Authentication** → enable *Email/Password*.
2. **Firestore** → create the database. Collections used:
   `users`, `learners`, `lessons`, `lesson_progress`, `assessments`, `games`,
   `game_sessions`, `dashboard_snapshots`.
3. **Storage** → enable it. Prefixes used: `avatars/`,
   `lesson_media/`, `pronunciation_recordings/`.

Collection and bucket names live in `core/constants/app_constants.dart`.

To point the REST client at a real API:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com/v1
```

---

## Testing

```bash
flutter test                                              # all 25
flutter test --update-goldens test/golden_capture_test.dart  # refresh golden
```

Covered: dashboard cubit states, full dashboard render, individual chart and
grid widgets, responsive breakpoints, and a golden image of the whole page.

> Golden images render text with the placeholder `Ahem` font (solid blocks) —
> that is normal for `flutter test`, not a rendering fault.
