# Progress

What is built, what is deferred, and what is **untested**. Kept honest: if something here says
"works", it was run. If it says "untested", no test covers it and nobody has proved it.

Owner's instruction of 22 December 2026: get a working app first. Tests other than burnout
scoring and encryption are not being written. `CLAUDE.md` → "Testing" records that rule.

## State of each feature

| # | Feature | State | Checked by |
|---|---|---|---|
| — | Phase 0 foundations, Buddy, components | Built | Tests from before the rule change, still passing |
| — | Accounts, consent, recovery code, encryption | Built | Tests from before the rule change, still passing |
| 1 | Check-in and Home | Built | `flutter analyze` clean |
| 2 | Support and the safety flow | Built | `flutter analyze` clean |
| 3 | MindBuddy chat and the Worker | Built | `flutter analyze`, `tsc --noEmit` and `eslint` clean |
| 4 | Journal | Built | `flutter analyze` clean |
| 5 | Burnout check | Built | `flutter analyze` clean, plus `burnout_score_test.dart` (8 cases, passing) |
| 6 | Insights charts | Built | `flutter analyze` clean |
| 7 | Breathing and grounding | Built | `flutter analyze` clean |
| 8 | Settings and account deletion | Built | `flutter analyze` clean |

## Added on 22 December 2026, at the owner's request

These were deferred until then. All of them are built and reachable.

| Feature | Where | Notes |
|---|---|---|
| Reminders (spec §12) | Settings, and an offer after the first check-in of the day | At most two a day, none 23:00–08:00 except an exam morning. Planned on the phone, 14 days ahead |
| Exam Mode (§7.9) | Home card, Settings | On by itself from 7 days before. Titles and dates are stored readable, and the form says so. Only the number of days goes to the Worker |
| Mood Wrapped (§7.11) | Home in the first week of a month, Insights | Needs 8 days in a finished month. The picture is made on the phone |
| Mood garden (§7.10) | Home, flower button | Drawn from check-ins, nothing extra stored |
| Future Me letters (§7.5) | Journal, Home when one is ready | Text encrypted with the data key. The opening date is readable |
| Late-night mode (§7.14) | By itself 00:00–05:00, switch in Settings | Dim colours, slower Buddy, a wind-down card |
| Voice typing (§7.4) | Chat | Uses the phone's own speech service. Hidden in demo mode |
| Focus timer, desk stretch, wind-down, sounds (§7.7) | Calm Corner | The four sounds are made by `app/tool/make_sounds.dart` |

**Not built, on the owner's instruction:** the app lock (§7.13). Nothing on screen mentions it.

**How these were checked.** `flutter analyze` is clean and the existing tests pass. Every new screen was
drawn at phone size in dark mode, in Urdu, and at 200% text at 360×640. Writing a letter, adding an
exam, the Exam Mode switch, a focus round, the wind-down and the 1am Home screen were each run through
once in demo mode with a throwaway script. No tests were added, on the owner's rule.

## Untested — the honest list

These are **in the code and working as far as the build goes**, but their test suites were
skipped on the owner's instruction. Each one is a thing a reviewer would normally expect to see
proved.

| Area | What is not proved | Risk if wrong |
|---|---|---|
| Firestore rules | ~~No emulator tests~~ — **corrected 22 Dec: they are tested.** `firebase/test/rules.test.js` has 31 cases covering every collection (profile, checkins, journal, letters, chat, burnout, exams, exercises, and an unknown path), for owner allowed, other user denied, signed out denied, unverified-email denied and bad data denied. All 31 pass. What is still unproved is that the **deployed** rules match this file | Low, for the rules themselves. The remaining risk is deploying and forgetting, so the cloud project runs different rules from the repo |
| Safety phrase layer | No safety test set (spec §15 asks for 60+ messages across English, Urdu and Roman Urdu). 26 urgent, 25 concern and 8 everyday patterns are in `safety_phrases.json`, and **none of them has been tried against a real message** | A missed urgent phrase means a student in danger is not shown Support. This is the single most important untested thing in the project |
| Account deletion | No test that deletion leaves nothing in Firestore, Auth or on the phone, and the resume-after-failure path has never been made to fail | Data could survive a deletion the user believes happened |
| Worker | No tests for token checks, limits, oversized bodies, injected system roles, stream format. The pieces written before the rule change (`validate`, `prompt`, `/health`, the daily limit) do have tests; the classifier, the burst limit, the SSE stream and the chat handler have none | A token check that does not hold would open the AI gateway to anyone |
| Safety layer 2 | Run by hand against the real model on six messages (English, Urdu, Roman Urdu), all labelled as expected. No proper test set | A classifier that returns prose instead of a level degrades to "could not check" — which is handled, but has not been seen happen |
| Every screen's states | No widget tests for loading, empty, error, offline, 200% text, right-to-left | Visual and accessibility regressions go unseen |
| Insights patterns | No tests for the 14-day / 5-day / 0.7 thresholds. The thresholds are in `PatternRules` and are applied in one place (`findPatterns`), but no test drives them | A pattern could be claimed on too little data |
| Offline sync | Not proved by the airplane-mode check spec §14 phase 3 asks for | A check-in made offline might not reach Firestore |
| Export | The export file has never been opened and read back. It is built from the same decrypted objects the screens show, but no test checks its shape | An export could be malformed, or could carry a field it should not |
| Breathing and grounding | No test for the timer, the phase order or the "did that help" write | A miscounted phase would be visible but silent |
| Reminders on a phone | Never seen arriving. What to book is worked out in code; the phone's delivery, the boot receiver and a tap opening the right screen are unproved | A reminder could come late, twice or not at all |
| Voice typing | Never run on a device. The simulator is a poor test of a microphone | The mic button could fail; typing is unaffected |
| Sounds | The files were made and checked for length, but not listened to on a phone, nor with the screen locked | A click at the loop point, or sound stopping on lock |
| Android | Never built here since the notification, microphone and icon entries were added | The Android build could fail, or reminders not show |
| Letters and exams against Firestore | The code matches the deployed rules on paper; no real letter or exam has been saved to the live database | A save could be refused, which the screen would show as an error |
| Recovery code behind the unlock | `local_auth` has never run on a device here | On a phone with no lock the code is shown with a warning; that path is reasoned about, not observed |

## Incomplete, and known to be

- **The model comparison has not been run** (spec §8, "Choosing the model"). The 44-prompt set
  is ready in `worker/eval/prompts.json`, but running it needs a Cloudflare account with
  Workers AI, which the owner has not created. The release check fails on it.
- **The Worker is deployed** (22 December 2026) at `https://mindbuddy.mindbuddy-worker.workers.dev`.
  `/health` answers and a request with no token gets 401. A chat from the app with a real Firebase
  token has not been confirmed yet.

Tests that **do** exist and must keep passing: encryption round trip and tampering, recovery code
checksum, burnout scoring, and the unit and widget tests written for phases 0–2.

## Feature 5 and 6 notes

**The burnout questionnaire is draft wording.** `app/assets/content/cbi_s.json` carries
`wordingVerified: false` and item text written from the theme list in spec §9, not the published
CBI-S items. The intro screen and the result screen both say so to the user in plain words, the
scoring test asserts the flag is still false, and `tools/release_check.sh` fails while it is.
Permission for academic use is also not yet confirmed. See `docs/OWNER_TODO.md`.

**Exam weeks are compared in the patterns**, once the user has added exams in Exam Mode: the seven days
up to and including an exam against the rest, under the same thresholds as the others.

## Feature 7 and 8 notes

**Settings has no app lock row.** The owner left it out of this version.

Everything else in spec §7.13 is there and works: nickname, semester end, theme, app language,
chat language, reduced motion, trusted contact, Support, AI consent, the recovery code behind the
device unlock, the privacy screen, export, both deletions, and about and licences.

**Reduced motion is real.** The switch overrides `MediaQuery.disableAnimations` for the whole app,
which Buddy and the breathing screen both already read.

**Deletion order.** Data first, Auth user last, with the encryption key removed just before the
account. Deleting the Auth user first would strand the Firestore documents — the rules only let
the owner read their own data, so nothing could ever reach them again. Every step is idempotent,
so pressing the button again after a failure picks up where it stopped, as spec §11 requires.

## State of the checks, 22 December 2026

All eight features are built. Every check the owner's rule asks for has been run:

- `flutter analyze` — **no issues**, with every feature in place.
- `flutter test --dart-define=APP_ENV=demo` — **197 passing, 0 failing.** These are the tests
  that existed before the rule change, plus the two the owner kept.
- `flutter build apk --debug --dart-define=APP_ENV=demo` — **builds**.
- Worker `npm run typecheck` and `npm run lint` — **both clean**.
- `tools/release_check.sh` — **fails, as intended**, on four owner-only items (see
  `docs/OWNER_TODO.md`): the support contacts' `lastVerified`, the CBI-S wording, the clinician
  review of the safety messages, and the chat model choice.

Two things had to be fixed along the way and are worth knowing about:

1. **The smoke test's `pumpAndSettle` calls were replaced with a bounded pump.** Buddy's idle bob
   is a repeating animation (spec §4), and `pumpAndSettle` waits for no frames to be scheduled, so
   it can never return on a screen Buddy is on. The nine assertions are unchanged; only the way
   the test waits changed. Before Home had a Buddy on it, the problem did not exist.
2. **Android core library desugaring is now on.** `flutter_local_notifications` requires it and
   the build failed without it. `compileSdk` is pinned to 37 for the same plugin.

## First run against real services, 22 December 2026

The app now runs in `prod` on the iOS simulator against the real Firebase project (Firestore in
`asia-south1`, rules deployed). Problems found and fixed on the way:

1. **Firebase was never initialised.** `bootstrap.dart` held a placeholder, so only demo mode worked.
2. **Dev would have written to the real project.** Replacing the Firestore settings dropped the
   emulator host.
3. **Sign-up hung on the splash screen after verifying.** The old ID token still said the address
   was unverified. The token is now refreshed first, and the splash screen has an error state.
4. **The Worker could not read Gemma 4's answers.** It expected `{response}` and the model sends
   `choices`, so replies would have been blank and the safety classifier never checked. The
   classifier also needed reasoning switched off to fit its 16-token limit.

**App icon and launch screen (22 December 2026).** Buddy, drawn from `buddy_geometry.dart`; the SVG
sources are in `app/tool/icon/`. Seen on the iOS simulator. The Android icons, including the
adaptive one, are in place but have not been built or seen on a device.

**Sample data.** The owner's own account holds invented entries dated 17 November to 21 December 2026,
added with `app/tool/sample_data.dart`. They are not real usage and must not be presented as such.
The same script removes them with `--dart-define=SAMPLE=remove`.
