# Decisions

Every choice that was not already fixed by `docs/PROJECT_SPEC.md`, with the reason and the date.
Spec §2 decisions are not repeated here unless something forced a change.

## Format

`## YYYY-MM-DD — <decision>` followed by **Why**, **Alternatives considered**, and
**Consequences** where they matter.

---

## 2026-12-22 — Toolchain installed per-user, not system-wide

Flutter 3.50.3 (Dart 3.14.3), Temurin JDK 21 and the Android command-line tools live in
`~/development/` and are put on PATH by `tools/setup_env.sh` → `.tool-env`.

**Why:** the build machine has no non-interactive `sudo`, so `apt install openjdk-21-jdk` is not
possible unattended. Tarball installs need no root and pin exact versions.

**Consequences:** `flutter`, `dart` and `sdkmanager` are not on the global PATH. Run
`source .tool-env` first. CI installs its own toolchain and does not use this file.

## 2026-12-22 — Android command-line tools build 13114758

**Why:** Google's published `repository2-1.xml` / `repository2-3.xml` manifests are stale and
list only up to build `9862592`. Probing newer builds directly: `11076708`, `12266719` and
`13114758` all return 200; `14139868` returns 404. So `13114758` is the newest available.

## 2026-12-22 — compileSdk 36, build-tools 36.1.0

**Why:** API 36 is the newest Android platform the SDK repository offers as of this date.
Build-tools 36.1.0 is the newest stable release matching that platform (37.x build-tools exist,
but there is no API 37 platform yet).

## 2026-12-22 — Flutter and Dart telemetry disabled

`flutter --disable-telemetry` and `dart --disable-analytics` were run on this machine.

**Why:** spec §11 — "No analytics, ad or crash SDKs in version 1." That rule is about the
shipped app, but keeping the build environment quiet too costs nothing and is consistent.

## 2026-12-22 — iOS is configured but cannot be built here

`flutter create` was run with `--platforms=android,ios` so the iOS project exists and stays in
step, but this is a Linux machine.

**Why:** an iOS build needs macOS, Xcode and an Apple Developer account. Recorded in
`docs/OWNER_TODO.md`. Spec §17 lists this as owner-only.

## 2026-12-22 — Android command-line tools pinned to revision 19.0, not 24.0

`sdkmanager "cmdline-tools;latest"` installs revision 24.0, which replaces the classic
`sdkmanager` with a new `android` CLI that **collects usage metrics by default** and offers only
a per-invocation `--no-metrics` flag. Flutter calls `sdkmanager` itself, so that flag cannot be
applied. Revision 19.0 (build 13114758, extracted from the downloaded zip) was restored instead.

**Why:** consistency with the decision above to keep the build environment free of telemetry, and
`flutter doctor` is green on either revision, so nothing is lost.

**Consequences:** `sdkmanager` stays the tool for SDK package management here. If a future
Flutter release needs the newer tooling, revisit this and record the trade-off.

## 2026-12-22 — Material comes from `package:material_ui`, not `package:flutter/material.dart`

All UI code imports `package:material_ui/material_ui.dart`.

**Why:** Flutter decoupled Material Design from the framework repository into the standalone
`material_ui` package. `package:flutter/material.dart` carries
`@Deprecated('Use package:material_ui/material_ui.dart instead. This feature was deprecated
after v3.47.0-0.0.pre.')` in Flutter 3.50.3, and `flutter create` now generates the new import.
`flutter analyze --fatal-infos` in CI would fail on the deprecated one.

**Consequences:** any snippet or tutorial written before Flutter 3.47 uses the old import and
must be adapted. `material_ui` is a direct dependency and is not removed as "template noise".

## 2026-12-22 — Node 26.15.1 LTS installed per-user

Downloaded from `nodejs.org/dist`, checksum verified against the release `SHASUMS256.txt`, and
unpacked into `~/development/node/`. `tools/setup_env.sh` puts it on PATH with the rest.

**Why:** the machine had no Node at all, and the Worker needs it for Wrangler, TypeScript and
Vitest. Same reason as the JDK: no non-interactive `sudo`.

## 2026-12-22 — `cupertino_ui` added as a dependency

Not in the spec §3 package list, because the spec predates Flutter's split of Material and
Cupertino out of the framework.

**Why:** `CupertinoPageTransitionsBuilder` and `GlobalCupertinoLocalizations` both moved to
`package:cupertino_ui` and the versions still in `package:flutter` are deprecated, which
`flutter analyze --fatal-infos` treats as an error. iOS is a declared target platform
(spec §1, O1), so the iOS page transition and the Cupertino localisations for `ur` are both
needed. `GlobalMaterialLocalizations` now comes from `material_ui`, not `flutter_localizations`.

## 2026-12-22 — Riverpod 3: `Notifier`, not `StateProvider`

`StateProvider` and `StateNotifierProvider` are in `package:flutter_riverpod/legacy.dart` in
Riverpod 3.5 and are not exported from the main entry point. Mutable state uses
`NotifierProvider` with a `Notifier` subclass. `Override` is exported from
`package:flutter_riverpod/misc.dart`.

## 2026-12-22 — Tab items use MergeSemantics, not `excludeSemantics`

The first version of the tab bar wrapped each item in `Semantics(…, excludeSemantics: true)`.
A semantics test caught that this also strips the `InkWell`'s tap and focus actions: the node
announced as a selected button but carried no action, so a TalkBack or VoiceOver user could hear
a tab and not open it, and switch access could not reach it. The item is now
`MergeSemantics > Semantics(label, hint, selected, button) > InkWell > ExcludeSemantics > content`,
which keeps the single announcement and both actions.

**Why it is recorded:** it is an easy mistake to repeat on every other control in the app. Any
widget that supplies its own label must exclude only its children's semantics, never its own
gesture detector's.

## 2026-12-22 — Two JDKs: 21 for Android, 25 for the Firebase emulators

`firebase-tools` 16 refuses to start an emulator on a JDK before 25, and Gradle with the current
Android Gradle Plugin is tested against 21. Both are installed under `~/development/`, and
`tools/setup_env.sh` exports `EMULATOR_JAVA_HOME` alongside `JAVA_HOME`. `firebase/package.json`
puts `EMULATOR_JAVA_HOME` on `PATH` for the emulator commands only — setting `JAVA_HOME` alone
is not enough, because firebase-tools runs whichever `java` it finds on `PATH`.

Both scripts fall back to `$JAVA_HOME` when `EMULATOR_JAVA_HOME` is unset, so a fresh machine
with one modern JDK needs no extra setup.

## 2026-12-22 — `keyCreatedAt` in the profile, and an extra setup stage

Spec §11 says a new phone must be asked for the recovery code. For the app to know *which*
question to ask, it has to tell "this account has no key yet" from "this account has a key, but
not on this phone". Nothing in the spec's Firestore layout carries that, so `users/{uid}` gains
`keyCreatedAt`: the time the key was first created, and nothing else. It is a timestamp, not the
key; the key and the recovery code are still never uploaded.

`AuthStage` gains `needsKeyRestore` to match. Without it, signing in on a second phone would
quietly create a second key and every existing entry would stop opening, with no warning.

`keyCreatedAt` is written only *after* the user confirms two groups of the code, so a key created
and then abandoned mid-setup sends them back to the code screen rather than onwards.

## 2026-12-22 — The age confirmation is kept on the device until consent

Spec §7.1 collects the date of birth at sign-up, and the Firestore rules refuse every write until
the email address is verified. So the profile document — where `ageConfirmed` lives — cannot be
created at sign-up. The flag is held in `core/local/local_prefs.dart` (secure storage, same
package as the key store) between sign-up and the consent step, and the profile is created there.

Still only the flag: no date of birth, no age, on the device or anywhere else.

## 2026-12-22 — The university row is hidden while the list is empty

Spec §17's default is "the owner's university only, plus Other". `assets/content/universities.json`
ships with an empty list and an owner note. Until the owner adds their university, the semester
setup leaves the row out rather than offering a dropdown whose only entry is "Other", which would
be a question with one answer.

## 2026-12-22 — A merge write must ask for a field to be deleted

`FirestoreProfileRepository.update` sends `FieldValue.delete()` for every optional field that is
null. A merge write leaves out what it does not mention, so without this, clearing a nickname or
a semester date would silently leave the old value in Firestore while the app showed it as gone.
`create` still omits absent fields, because there is nothing to clear.

## 2026-12-22 — The Worker's test types are wired to the project's own `Env`

`cloudflare:test` types `env` as `Cloudflare.Env`, which `@cloudflare/workers-types` leaves empty
until `wrangler types` writes it — so the Workers-runtime tests were typechecking against nothing.
`worker/test/worker/env.d.ts` now augments `Cloudflare.Env` with `src/config.ts`'s `Env`, and
`tsconfig.json` includes `@cloudflare/vitest-plugin/types`, `@types/node` and the plugin's module
declarations.

With the types resolving, the linter saw that `SELF` and `env` from `cloudflare:test` are
deprecated. `env` now comes from `cloudflare:workers`. `SELF` stays, with a file-level exemption
and a reason: its replacement, `exports.default.fetch()`, needs the entrypoint types that
`wrangler types` generates and that this repository does not keep. Phase 5 revisits it when the
chat route lands.

## 2026-12-22 — Testing reduced to analyze plus a demo build, on the owner's instruction

The owner needs a working app before a test suite. New tests are not written, except one for
burnout scoring and one for encryption. `CLAUDE.md` carries the rule; `docs/PROGRESS.md` lists
what is consequently unproved.

**Why:** the owner's call, stated explicitly and repeated. It is their project and their deadline.

**Consequences:** the Firestore rules, the safety phrase layer, account deletion and the Worker
are all in the code but unproved. The rules in particular are the real privacy boundary, so an
error there would not be caught by anything. This is recorded rather than hidden.

## 2026-12-22 — Custom tag names ride inside the check-in's encrypted note blob

Spec §11's table puts "custom tag names" among the things the project owner cannot read, but
§11's Firestore layout gives `checkins` only one encrypted field, `note`. So a check-in's
`tags[]` holds **preset tag ids only**, and anything the user typed goes into the `note` blob's
JSON payload as `customTags`.

**Why:** a custom tag can be a person's name. Storing it in the plain `tags[]` array would make
the privacy table untrue, and "never claim more privacy than the code delivers" is a product
principle. The document shape stays exactly as §11 prescribes, and the rules did not need
changing — the blob is opaque to them either way.

**Alternatives considered:** adding a second encrypted field to the check-in document and to the
rules. Rejected because it departs from the spec's stated layout for no gain.

**Consequences:** grouping Insights by a custom tag needs the documents decrypted first, which is
on-device work anyway (spec §3).

## 2026-12-22 — Loading placeholders are static blocks, not spinners

`AppLoadingBlock` is a flat, still card in the track colour.

**Why:** Soft Pop has no spinners — depth comes from flat colour blocks (spec §4) — and reduced
motion asks for no perpetual animation. It also means a screen that is waiting can still settle,
so the app can be driven end to end without an indicator that never stops.

**Consequences:** the Support screen still uses a `CircularProgressIndicator` from phase 2. It
should move to `AppLoadingBlock` in the polish pass.

## 2026-12-22 — The chat meta event carries `safetyChecked`, not a fake level

Spec §8's meta event has `safety: "none" | "concern" | "urgent"`. The Worker sends an extra
boolean, `safetyChecked`, and the app reads it.

**Why:** when layer 2's classifier times out or errors, the Worker has no level. Sending `none`
would mean "checked, and the user is fine" — which is exactly the thing the hard rule forbids:
never treat a failed safety check as proof of safety. Sending `concern` instead would show a
support card to everyone whose request happened to be slow, which trains people to ignore it.

**Alternatives considered:** a fourth level, `unknown`. Rejected because every client would have
to learn a new value, whereas an absent boolean defaults to the safe reading.

**Consequences:** `SafetyOutcome.showSupport` is `level.needsSupport || !checked`, so Support is
reachable from an unchecked turn without the app asserting anything about the text.

## 2026-12-22 — A user can be charged a daily message for a reply that fails mid-stream

`handleChat` consumes the daily allowance before the model call, and does not refund it if the
stream dies partway.

**Why:** a refund needs the stream's outcome, which is only known after the response has been
handed to the runtime; writing to D1 after that point is unreliable, and a refund path that can
itself fail is a way to hand out free messages. The limit is 30 a day (spec §13), so the cost of
the occasional lost message is small.

**Consequences:** a user on a bad connection can lose a message from their daily count. The app
shows the offline fallback, not an error, so it reads as a connection problem rather than a
charge. If this bites in practice, the fix is a refund row reconciled on the next request, not a
write from a dying stream.

## 2026-12-22 — The deferred features are built, without the app lock

The owner asked for all of them, and the extras, and to leave the app lock out.

**Consequences:** `audio_session` was added to `pubspec.yaml`. It was already pulled in by `just_audio`;
the app now uses it directly so that sounds keep playing with the screen locked. The four sounds are
generated by a script instead of downloaded, so there is no licence to track. Voice typing uses the
phone's own speech service, which means Apple or Google may process the sound; the app says so before
the first use and on the privacy screen. Exam titles are not encrypted, and the form says so.
