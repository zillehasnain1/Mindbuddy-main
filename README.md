# MindBuddy

A Flutter app for university students: track your mood and stress in about ten seconds a day,
screen yourself for burnout with a published questionnaire, keep a private encrypted journal,
see how your weeks actually went, and talk to an empathetic AI companion that replies in your
own language — including Roman Urdu.

Built as a university project. `docs/PROJECT_SPEC.md` is the full specification and the source
of truth for everything in this repository.

> **Screening, never diagnosis.** MindBuddy never tells anyone they "have" a condition, and the
> AI is never the only safety layer. In a crisis the app points to real people.

## Current state — read this before trying it

All eight features are built and the demo mode runs end to end. **It is not ready for real
users**, and three things in particular are not what a casual read of this README would suggest:

- **The burnout questions are draft wording, not the published CBI-S items.**
  `app/assets/content/cbi_s.json` carries `wordingVerified: false` and item text written from the
  instrument's published *themes*. The real items must be taken from the paper before anyone
  relies on a result. The app says so on screen; `tools/release_check.sh` fails while the flag is
  false. Permission for academic use is also not yet confirmed.
- **The helpline numbers have not been rung.** Every contact in
  `app/assets/content/support_pk.json` has `lastVerified: null`. They came from public
  directories and are unconfirmed.
- **The safety messages have not been reviewed by a clinician.**
  `app/assets/content/safety_messages.json` has `reviewedByClinician: false`.

`tools/release_check.sh` fails on exactly these items, by design. Do not bypass it.
`docs/PROGRESS.md` lists what is built, what is deferred and what is untested, and
`docs/OWNER_TODO.md` lists what only the project owner can do.

## Objectives

| # | Objective | Where it lives |
|---|---|---|
| O1 | Mobile app in Flutter | the whole of `app/` |
| O2 | Monitor daily mood and emotional state | `features/checkin`, `features/home` |
| O3 | Detect burnout risk with a psychological questionnaire | `features/burnout` (CBI-S) |
| O4 | Wellness recommendations and stress management | `features/calm`, the suggestions engine |
| O5 | Personal digital journal | `features/journal` (encrypted) |
| O6 | Visualise mood and stress trends | `features/insights`, `features/wrapped` |
| O7 | Empathetic AI companion in the user's language | `features/chat` + `worker/` |

## Repository layout

```
CLAUDE.md     working rules for anyone (or anything) changing this repo
docs/         the spec and the documents listed in spec §16
design/       approved screen designs
app/          the Flutter project
worker/       the Cloudflare Worker that fronts the AI model (TypeScript)
firebase/     Firestore security rules, indexes and rules tests
tools/        local helper scripts
```

## Running it

### Demo mode — no accounts, no internet, no setup

Demo mode is the fastest way to see the app, and the backup for a live presentation. It uses
seeded fake data and talks to nothing.

```bash
cd app
flutter pub get
flutter run --dart-define=APP_ENV=demo
```

Everything in demo mode is sample data. Names and numbers are invented.

### Development — Firebase emulators and a local Worker

See `docs/SETUP_FIREBASE.md` and `docs/SETUP_CLOUDFLARE.md`, then:

```bash
flutter run --dart-define=APP_ENV=dev
```

### Release — real Firebase and the deployed Worker

```bash
flutter build apk --release \
  --dart-define=APP_ENV=prod \
  --dart-define=WORKER_URL=https://<your-worker>.workers.dev
```

## Setting up the toolchain

Flutter 3.50.3 (Dart 3.14.3) is required; `app/pubspec.lock` pins every package, so
`flutter pub get` resolves the same versions everywhere.

### macOS

```bash
brew install --cask flutter
flutter --version              # must report 3.50.3

cd app && flutter pub get && flutter run --dart-define=APP_ENV=demo
```

For the iPhone simulator also install Xcode and CocoaPods
(`sudo gem install cocoapods`). **The iOS build has never been run** — the `ios/` folder is kept
in step with the project but has only ever been built for Android, so expect to fix something
the first time.

### The original Linux build machine

Flutter, the JDK and the Android SDK are installed per-user under `~/development/` and are not
on the global PATH:

```bash
bash tools/setup_env.sh   # writes .tool-env (git-ignored)
source .tool-env          # then flutter / dart / sdkmanager work
```

Temurin JDK 21, Android SDK platform 37 with build-tools 36.1.0. Android core library
desugaring is on, because `flutter_local_notifications` requires it.

**iOS cannot be built there** — it needs a Mac and an Apple Developer account. See
`docs/OWNER_TODO.md`.

## Tests

```bash
cd app && flutter analyze && flutter test --dart-define=APP_ENV=demo
cd worker && npm run typecheck && npm run lint && npm test
cd firebase && npm test      # Firestore rules, needs the emulator
```

As of 22 December 2026: `flutter analyze` is clean, **197 app tests pass**, the worker's
typecheck and lint are clean, and **31 Firestore rules tests pass**. The owner cut the remaining
test suites to get a working app first — `docs/PROGRESS.md` lists, honestly, what that leaves
unproved. The short version: the safety phrase list has never been run against a real message,
and account deletion has never been proved to leave nothing behind.

## Privacy, in short

Mood, stress, sleep and tags are stored in Firestore under rules that only the account owner can
pass. Journal text, mood notes, Future Me letters, chat history, burnout answers and scores are
**encrypted on the phone** with AES-256-GCM before they are uploaded; the key never leaves the
device and is never uploaded. A recovery code — the key itself, written in readable groups — is
shown once at setup and again in Settings behind a device unlock. Lose it and encrypted items
cannot be recovered, by you or by anyone else.

The chat message being answered travels over HTTPS to the Worker and to Workers AI. The Worker
stores no message text and never logs it, and never receives your name, email, user ID,
university, journal text or burnout scores.

There is no analytics, advertising or crash-reporting SDK in version 1. There is no view of your
data for your university.

The full breakdown of what is stored where is in spec §11 and is repeated in plain words on the
app's own privacy screen.

## Credits and sources

The burnout questionnaire is the Copenhagen Burnout Inventory, Student version (Campos, Carlotto
& Maroco, 2013); it is cited in the app. **The items shipped here are draft paraphrases, not the
published wording** — see "Current state" above. Support contacts for Pakistan are listed in
`app/assets/content/support_pk.json` with the directory each came from, none yet verified by
telephone. Full source list: spec §18.
