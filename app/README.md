# MindBuddy — the Flutter app

This is the Flutter project. The documentation lives at the repository root: start with
[`../README.md`](../README.md), and read [`../CLAUDE.md`](../CLAUDE.md) before changing anything.

```bash
flutter pub get
flutter run --dart-define=APP_ENV=demo    # no accounts, no internet, seeded fakes
```

`APP_ENV` picks the environment and defaults to `demo`, so a plain `flutter run` never reaches
for a backend that has not been set up. The other two are `dev` (Firebase emulators and a local
Worker) and `prod` (real Firebase, and `--dart-define=WORKER_URL=…`).

Layout follows `../docs/ARCHITECTURE.md`: every feature is `data/`, `domain/`, `presentation/`,
widgets never touch Firebase or HTTP directly, and every repository has a fake used by demo mode
and the tests.
