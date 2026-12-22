# CLAUDE.md — working rules for MindBuddy

`docs/PROJECT_SPEC.md` is the source of truth **except for testing and build order**, which the
owner changed on 22 December 2026 — see "Testing" and "Build order" below. Those two sections of
this file win over spec §14 and §15. Everywhere else the spec wins.
Read the relevant spec section before you build a screen, a score, a rule or an endpoint.

## Product principles (spec §1)

1. A check-in takes about 10 seconds. Everything beyond the mood tap is optional.
2. No guilt. No streak loss, no dying plants, no "you missed a day".
3. Screening, never diagnosis. The app never says a user "has" anything.
4. Real people come first in a crisis. The AI is never the only safety layer.
5. Never claim more privacy than the code delivers.

## Hard rules — do not break these

- **Secrets.** Firebase *client* config is not a secret. Service-account keys and Cloudflare
  API tokens are. Never commit them, never print them, never put them in a test fixture.
- **Logging.** No sensitive text in logs, notifications, URLs or error reports. The Worker logs
  status, duration and error code only — never bodies, tokens or model output.
- **Worker request body.** Never send name, email, user ID, university, journal text or burnout
  scores to the Worker. Context is mood, stress, examInDays, localHour, preferredLanguage only.
- **Age.** Store `ageConfirmed: true`. Never store a date of birth or an age.
- **Encryption.** Only `package:cryptography` standard primitives (AES-256-GCM). No home-made
  crypto, no custom KDF, no reused nonces. The data key and recovery code are never uploaded.
- **"Only you can see this"** may appear only beside items that are actually encrypted (§11).
- **Safety.** Never treat a failed safety check as proof of safety. Quota and rate limits must
  never hide Support. The app never contacts anyone by itself, never blocks the user from
  typing, and never promises confidentiality.
- **Questionnaire wording.** Do not invent CBI-S item wording. Draft wording stays
  `wordingVerified: false` and the release check must fail while it is false.
- **Support contacts.** A null `lastVerified` must make the release check fail. Do not display
  "24/7" for Umang until the owner confirms the hours.
- **No analytics, ad or crash SDKs in version 1.**
- **No university-facing view.** There is no export of a user's data to their university.
- **Never cut** safety, Firestore rules, encryption or account deletion, whatever the deadline.

## Architecture (spec §3)

- Widgets never call Firebase or HTTP directly. Feature → repository interface → implementation.
- Every repository has an interface, a real implementation and a **fake** used in tests and demo mode.
- All insights, patterns, scores and suggestions are computed on the phone.
- Feature folders are `data/`, `domain/`, `presentation/`.

## Environments

| env | how | what it talks to |
|---|---|---|
| `demo` | `flutter run --dart-define=APP_ENV=demo` | nothing — seeded fakes, no Firebase, no Worker |
| `dev` | `--dart-define=APP_ENV=dev` | Firebase emulators + local Worker |
| `prod` | `--dart-define=APP_ENV=prod --dart-define=WORKER_URL=…` | real Firebase + deployed Worker |

Demo mode must run on a fresh clone with no accounts and no internet.

## Testing — owner's rule, 22 December 2026 (replaces spec §15)

The owner is short on time and needs a working app first. Spec §15 and the per-phase test
gates in §14 **do not apply**.

- **Do not write new tests.** No widget, golden, integration or rules tests, and no coverage
  targets. Tests written before this date stay in the repository and must keep passing.
- **Two tests are still required:** one short test for burnout scoring (spec §9) and one for
  encryption (round trip and tampering). The encryption one already exists as
  `app/test/core/crypto_test.dart`.
- **The check after each feature** is `flutter analyze` with no errors, plus a demo-mode build.
  Run it once per feature, not per file.
- Safety, the Firestore rules, encryption and account deletion stay **in the code**. Only their
  long test suites are skipped, and every one of them is listed as untested in
  `docs/PROGRESS.md`. This is the one place that record lives — keep it honest.

## Build order — owner's order, 22 December 2026 (replaces spec §14)

Phases 0–2 are built and committed. The rest is built in this order, without stopping between
features: **1** check-in and Home · **2** Support and the safety flow · **3** chat and the Worker ·
**4** journal · **5** burnout check · **6** insights charts · **7** breathing and grounding ·
**8** settings and account deletion.

**The deferred features are built.** On 22 December 2026 the owner asked for everything that had been
deferred, except the app lock: Exam Mode, Mood Wrapped, the mood garden, Future Me letters,
late-night mode, reminders, voice typing in chat, and the rest of the Calm Corner (focus timer, desk
stretch, wind-down, sounds). **The app lock stays out**, so nothing on screen mentions it.
**Every button the user can see must work.** No dead buttons, and no "coming soon".

## Conventions

- **Import Material from `package:material_ui/material_ui.dart`**, never
  `package:flutter/material.dart` — the latter is deprecated in Flutter 3.50.

- Packages are added with `flutter pub add` so current stable versions resolve. Check a
  package's current docs before using its API.
- A swapped or dropped package is recorded in `docs/DECISIONS.md` with the reason.
- All user-visible strings live in ARB files (`en`, `ur`). Urdu strings are marked for
  native-speaker review in `docs/OWNER_TODO.md`.
- Dates that mean "the user's day" are stored as `localDate` (`yyyy-MM-dd`), never derived
  from a timestamp at read time.
- Every screen has loading, empty, error and offline states. No placeholder text, no dead
  buttons, no fake success messages.
- `docs/PROGRESS.md` records what is built, what is deferred and what is untested. Update it as
  part of each feature, not at the end.

## Local toolchain on this machine

Flutter, the JDK and the Android SDK live in `~/development/` and are not on the global PATH.
Source `./.tool-env` (git-ignored, written by `tools/setup_env.sh`) before running
`flutter`, `dart` or `sdkmanager`.

iOS cannot be built here — it needs a Mac and an Apple Developer account (see `docs/OWNER_TODO.md`).
