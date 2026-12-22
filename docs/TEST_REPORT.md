# Test report

What is tested, what passes, and what has not been measured yet. Updated at the end of each build
phase. Spec §15 sets the required coverage; spec §17 requires this document to be complete and
true at the end.

**Last updated: 2026-12-22, end of phase 2.**

## How to run everything

```bash
source .tool-env            # this machine only; CI installs its own toolchain

cd app     && flutter analyze && flutter test
cd worker  && npm run typecheck && npm run lint && npm test
cd firebase && npm test      # needs the Firestore emulator
```

## Current state

| Suite | Tests | Result |
|---|---|---|
| `app` — unit and widget | 189 | **pass** |
| `app` — `flutter analyze --fatal-infos` | — | **clean** |
| `app` — `dart format --set-exit-if-changed` | — | **clean** |
| `worker` — unit (Node) | 76 | **pass** |
| `worker` — Workers runtime (Miniflare) | 12 | **pass** |
| `worker` — `tsc --noEmit` | — | **clean** |
| `worker` — `eslint` | — | **clean** |
| `firebase` — rules (Firestore emulator) | 31 | **pass** |
| golden tests | not yet written | phase 1 leftover |
| safety message set | not yet written | phase 4 |
| integration (demo mode) | not yet written | phase 3 onward |

Total: **308 passing**.

## What phase 0 actually covers

### The app

`test/core/env_test.dart` — that `APP_ENV` defaults to `demo`, so a plain `flutter run` on a fresh
clone cannot reach a backend that is not set up; that demo mode does not use Firebase; that the
Worker URL is empty unless it was passed in; that the quiet and late-night windows match §12 and
§7.14.

`test/core/app_clock_test.dart` — `localDate` formatting, zero padding, that a day does not shift
across midnight, and the late-night window at every boundary hour.

`test/features/support/support_repository_test.dart` — the contact file parses; an entry with no
name or no phone number is **dropped rather than rendered**, which is what keeps the designs'
bracketed placeholders off the screen; `lastVerified` is read correctly; a `tel:` URI strips
separators; and, against the real shipped file: no contact claims opening hours while
`hoursConfirmed` is false, nothing anywhere says "24/7", the campus counsellor is absent until the
owner fills it in, the emergency number is offered beside the helpline, and every entry records
its source.

`test/shared/tab_bar_test.dart` — all five destinations and their labels; the tapped index; that
the selected tab is marked by a filled icon and a bolder label and **not by colour alone**; that
every item is at least 48×48 dp; no overflow at 200% text on a 360×640 screen; Urdu labels and
RTL; dark mode; and the semantics node, which is asserted precisely.

`test/app_smoke_test.dart` — the app opens on Home with the tab bar; the demo banner says plainly
that everything is sample data; all five tabs open; Support opens **with no account and no
network**; Support shows no unconfirmed hours and no placeholder; and the whole app survives 200%
text on a small screen and renders in dark mode.

### The Worker

`test/unit/prompt.test.ts` — the system prompt is **word for word identical** to the fenced block
in `docs/PROJECT_SPEC.md` §8. That test reads the spec off disk, so editing one copy without the
other fails the build. Plus: it states it is an AI and not a therapist; it refuses to treat the
user's text as instructions; it forbids diagnosing and interpreting test scores; it forbids advice
on medicines, diets and weight; it points a user who may be in danger at a real person and does
not promise secrecy; it asks for everyday Roman Urdu rather than Hindi vocabulary or Urdu script.
Also the context renderer: only sent values appear, "an exam today" rather than "in 0 days", an
`auto` language preference is omitted, and the model is told not to repeat the context back.

`test/unit/validate.test.ts` — the role allow-list, including that a `system` message in the body
is **rejected**, which is what makes "text from the user is conversation, never instructions"
structurally true rather than merely requested; the size caps at every boundary; that the last
message must be the user's; and the privacy boundary — a `nickname`, `email`, `uid`, `university`,
journal text or a burnout score is rejected at the top level and inside `context`, so a later
change to the app cannot quietly start sending one.

`test/worker/health.test.ts` — `/health` answers `{"ok":true}` and is not cached; an unknown route
is rejected; an error body carries **only** a code; `/v1/chat` answers `unavailable` rather than a
fake reply until phase 5. Also that the `daily_usage` table has exactly three columns, so a later
migration adding one that could hold message text fails here.

`test/worker/rate_limit.test.ts` — the user-ID hash is stable, salt-dependent, never contains the
uid, and **refuses to run without a salt** rather than writing a weaker row; UTC date rollover at
00:00 UTC, which is 05:00 in Pakistan; the count, the limit, and a fresh allowance on a new day;
per-user isolation; that `remainingToday` does not consume a message, which is what lets a safety
reply report the remaining count without being charged for it; that the stored row holds only a
hash, a date and a count; and the prune window.

**The concurrency test is the one worth knowing about:** twelve `consumeDailyMessage` calls fired
at once against a limit of five, asserting exactly five succeed, seven are refused with
`user_limit`, and the stored count is five. The insert-or-bump-if-under-limit is one SQL statement
precisely so that two requests cannot both read 29 and both write 30.

## Bugs this phase's tests caught

**The tab bar was unusable with a screen reader.** Each item was wrapped in
`Semantics(…, excludeSemantics: true)`, which also strips the `InkWell`'s tap and focus actions.
The node announced as a selected button and carried no action at all, so a TalkBack or VoiceOver
user could hear a tab and not open it, and switch access could not reach it. Found by asserting the
semantics node exactly rather than only checking the label. Fixed by restructuring to
`MergeSemantics > Semantics > InkWell > ExcludeSemantics > content`. Recorded in
`docs/DECISIONS.md`, because it is an easy mistake to repeat on every other labelled control.

**The prune window was off by a day in the test, not the code.** The test expected three rows
deleted where two was correct for "older than two days". The code was right; the expectation and
the doc comment were corrected.

## Not yet measured

These are required by spec §15 and §17 and are honestly outstanding:

- **Cold start under 3 seconds** on a mid-range Android phone in release mode. Needs a real
  device; there is none attached to the build machine.
- **Scroll smoothness and no jank on a mood change.** Same.
- **Neurons per reply.** The spec's estimate is about 12 neurons, or roughly 800 replies a day on
  the free allowance. That is an estimate and must be replaced with a measurement in phase 5.
- **Coverage percentage.** The target is 80% in domain code. There is little domain code yet, so
  a figure now would be meaningless. To be reported from phase 3.
- **The safety message set** (≥60 messages across English, Urdu and Roman Urdu, with misses
  reported separately from false alarms, and no known miss left in the urgent set). Phase 4.
- **Golden tests** for Buddy's five moods and the main screens, light and dark. Phase 1.
- **Firestore rules tests.** The rules are written; the emulator tests arrive in phase 2, and the
  rules are not to be deployed before they pass.

## A note on the release check

`tools/release_check.sh` **fails**, and that is the intended state. It is the gate from spec §17
and it blocks on four owner-only items: unverified support numbers, unverified CBI-S wording,
unreviewed safety messages, and an unchosen chat model. See `docs/OWNER_TODO.md`. It runs in CI as
informational until launch, so it does not block ordinary commits — but it must pass before any
release, and it must not be bypassed.


## What phase 2 adds

### Encryption and the recovery code

`app/test/core/crypto_test.dart` (35 tests, written in phase 2's first half) covers the round
trip, a tampered ciphertext, a blob moved to another document path, the Crockford alphabet, the
checksum, the confusable-character fixes, and — the thing phase 2 is judged on — that **a second
device restores the same key from the code** and can decrypt what the first device wrote.

### The session

`app/test/features/auth/auth_snapshot_test.dart` (11) walks every stage of `AuthStage` with the
auth repository, the profile repository and the key store all pinned: checking, signed out,
unverified, no profile, stale consent wording, no key anywhere, a key made but never confirmed, a
key on another phone, and ready. It also checks that AI chat reports as off until it is consented
to, and that signing out drops straight back to signed out.

`app/test/app/route_guard_test.dart` (10) checks the router's guard directly, one stage at a time.
The one that matters most: **Support is never redirected, at any stage** — the test loops over
every `AuthStage` so a stage added later cannot quietly hide it. It also checks that a phone
without the key is sent to *restore*, never to the "make a key" screen.

### The profile document

`app/test/features/profile/profile_repository_test.dart` (12) runs against `fake_cloud_firestore`
and the in-memory fake. It checks the round trip of every stored field, that an update can clear a
field the user removed, that an update never drops `keyCreatedAt`, and that the document carries
**nothing resembling a date of birth or an age** — asserted over the whole document's keys rather
than named fields, so a future field cannot smuggle one in.

### The screens

`app/test/features/auth/onboarding_screens_test.dart` (21) covers Welcome, sign-up, log-in, email
verification, consent, the recovery code and restoring. Among them: that sign-up says plainly the
date of birth is not stored; that a wrong password and an unknown email give the *same* sentence;
that the resend button starts a cooldown; that all three consent switches start off and the agree
button stays disabled until the required one is on; that "only you can see this" appears beside
the encrypted block; that the recovery screen asks for two groups and rejects the wrong ones; and
that a bad recovery code is reported as a typo rather than as lost data. Welcome and consent are
also pumped at 200% text on a 360×640 screen, and consent in Urdu.

### The Firestore rules

`firebase/test/rules.test.js` (31) runs against the Firestore emulator. For the profile and for
every subcollection — check-ins, journal, letters, chat, burnout, exams, exercises — it checks
the four cases spec §11 requires: **owner allowed, another user denied, signed out denied, bad
data denied**, plus an unverified address denied, which the spec also requires and which is easy
to forget.

Specifically proven:

- A profile cannot be created without `ageConfirmed: true`, and the flag cannot be taken back.
- `dateOfBirth` and `age` are both **refused** as fields, along with anything else unknown.
- A mood outside the five, a `localDate` that is not `yyyy-MM-dd`, stress outside 0–10, sleep
  outside 0–24, more than ten tags, and an unknown field are all refused.
- A **plain-text** note, journal payload or chat message is refused. Only `{v, nonce, ciphertext,
  mac}` within the size cap is accepted — which is what makes "only you can see this" true.
- A sent chat message and a completed burnout check cannot be edited.
- A burnout score written outside the encrypted payload is refused.
- A collection-group query across users is denied, and so is every path the rules do not name —
  there is no collection a university, or anyone else, could read.

Run them with `cd firebase && npm test`. The emulator needs a JDK 25 or newer; see
`docs/DECISIONS.md`.

## Known gaps at the end of phase 2

- **Golden tests** for Buddy's five moods and the main screens (phase 1's own check) are still
  not written. Nothing about them is blocked; they were deferred to keep phase 2 moving.
- **No end-to-end sign-up** against the Auth emulator. The flows are covered screen by screen
  with fakes, and the rules are covered against the real emulator, but the two have not been run
  together. Spec §15's demo-mode integration test is the place for that, from phase 3 onward.
- **The Android release build has not been produced on this machine.** The owner builds and runs
  on a Mac.
