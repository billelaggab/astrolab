# Astrolab — Scientific Calculator

Astrolab is an offline, Android-first scientific calculator built with Flutter and Material Design 3.

Named after the astrolabe, a historical instrument used for astronomical measurements and calculations, Astrolab brings a modern calculator experience to Android.

> **Project status:** See [docs/ROADMAP.md](docs/ROADMAP.md) for the current implementation status. Planned features must not be treated as available until implemented and tested.

## Product Identity

| Item | Value |
|---|---|
| App display name | `Astrolab` |
| Google Play title (English) | `Astrolab Scientific Calculator` |
| Google Play title (Arabic) | `أسطرلاب: آلة حاسبة علمية` |
| Android application ID | `com.dzair.astrolab` |
| Dart package name | `astrolab` |

The Play Store titles are store listing metadata. The application display name is `Astrolab`.

## V1 Scope

The planned V1 includes:

- Basic arithmetic, decimals, parentheses, and expression editing.
- Scientific functions, including trigonometry, powers, roots, and logarithms.
- DEG and RAD angle modes.
- The constants `pi`, `e`, and `Ans`.
- Local calculation history.
- Persistent theme and application settings.
- English and Arabic localization.
- Light, dark, and system themes.
- Responsive portrait and landscape layouts.
- Accessible controls and optional haptic feedback.

Graphing, matrices, symbolic algebra, equation solving, and step-by-step solutions are outside the V1 scope.

## Technology

| Area | Technology |
|---|---|
| UI | Flutter and Material Design 3 |
| Language | Dart |
| State management | Riverpod |
| Architecture | Feature-first with MVVM-style presentation state |
| Math engine | Pure Dart, independent from Flutter widgets |
| History | SQLite using `sqflite` |
| Settings | SharedPreferences |
| Localization | Flutter localization and `intl` |
| Testing | `flutter_test` and integration tests where practical |

## Getting Started

### Prerequisites

Install a current stable Flutter SDK and confirm that Android tooling is available:

```bash
flutter doctor
```

### Install Dependencies

```bash
flutter pub get
```

### Run the Application

```bash
flutter run
```

To select a device:

```bash
flutter devices
flutter run -d <device-id>
```

## Quality Checks

Run these commands from the repository root:

```bash
dart format .
flutter analyze
flutter test
flutter test --coverage
flutter build apk --debug
```

Integration tests may require a running emulator or connected device. See [docs/TESTING.md](docs/TESTING.md) for the testing strategy.

## Project Structure

```text
lib/
  app/                    Application shell and composition
  core/                   Shared errors, theme, and utilities
  features/
    calculator/
      domain/             Pure-Dart math engine and contracts
      application/        Calculator state and controllers
      presentation/       Calculator screens and widgets
    history/
      data/               SQLite implementation
      domain/             History model and repository contract
      application/        History state and actions
      presentation/       History UI
    settings/
      data/               Settings persistence
      application/        Settings state
      presentation/       Settings UI
  shared/                 Shared widgets

docs/                     Product and engineering documentation
test/                     Unit and widget tests
integration_test/         Integration tests, when present
```

## Mathematical Behavior

Examples of the intended V1 contract:

| Expression | Mode | Expected result |
|---|---|---:|
| `2 + 3 * 4` | Any | `14` |
| `(2 + 3) * 4` | Any | `20` |
| `2^3^2` | Any | `512` |
| `-2^2` | Any | `-4` |
| `sin(30)` | DEG | `0.5` |
| `sin(pi/2)` | RAD | Approximately `1` |
| `5!` | Any | `120` |

V1 uses IEEE-754 `double` arithmetic. It is not an arbitrary-precision or symbolic mathematics system.

See [docs/MATH_ENGINE.md](docs/MATH_ENGINE.md) for the complete mathematical contract.

## Privacy

Core calculations and history are intended to remain on the device. V1 does not require an account or backend.

The application should provide a clear-history action. Review Android backup behavior before public release.

## Documentation

- [Implementation prompt](docs/IMPLEMENTATION_PROMPT.md)
- [Product requirements](docs/PRD.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Math engine](docs/MATH_ENGINE.md)
- [UI and UX](docs/UI_UX.md)
- [Data and storage](docs/DATA_AND_STORAGE.md)
- [Testing](docs/TESTING.md)
- [Roadmap](docs/ROADMAP.md)
- [Contributor and agent instructions](AGENTS.md)

## Contributing

Keep changes focused, add suitable tests, and update the documentation when behavior changes. Mathematical and persistence logic must remain outside widgets.

## License

No project license has been selected yet. Add an appropriate `LICENSE` file before public distribution.