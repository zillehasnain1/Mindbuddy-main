# Owner to-do

Things only the owner can do. The build is blocked on some of these; the rest block a real
release. Spec §17 is the source of this list.

## Blocks the release check (the script fails while these are undone)

- [ ] **Check the CBI-S item wording** against the published paper (spec §18, Campos, Carlotto &
      Maroco 2013) and set `wordingVerified: true` in `app/assets/content/cbi_s.json`.
      Until then the app shows clearly-marked draft wording.
- [ ] **Confirm permission** for academic use of the CBI-S.
- [ ] **Verify every support contact** in `app/assets/content/support_pk.json` and set
      `lastVerified` on each. All start as `null`.
      - Umang mental health helpline 0311-7786264 — directories disagree on the hours
        (some say 24/7, one says weekdays 9–5). **The app must not display "24/7" until this is
        confirmed.**
      - Rescue / ambulance 1122 — coverage varies by area; confirm it works where students are.
      - Police 15.
- [ ] **Supply the campus counsellor's** name, phone number and office hours.
- [ ] **Have a counsellor or psychology teacher review** the crisis phrase list
      (`app/assets/content/safety_phrases.json`) and every fixed safety message
      (`app/assets/content/safety_messages.json`), in English, Urdu script and Roman Urdu,
      before any real user sees them. Then set `reviewedByClinician: true` in both.
      The release check fails on the messages file while it is false.
      - The app **does** show the draft messages meanwhile. A student in trouble needs a
        helpline now, and an unreviewed sentence that points at one beats a blank screen.
        What is blocked is the release, not the user.
- [ ] **Choose the chat model** after the comparison in `worker/eval/` — you judge the Urdu and
      Roman Urdu quality.

## Accounts and infrastructure

- [ ] Create the **Firebase project**, enable Email/Password sign-in, create Firestore.
      Follow `docs/SETUP_FIREBASE.md`. Stay on the no-cost Spark plan.
- [ ] Create the **Cloudflare account** and approve the Worker deployment.
      Follow `docs/SETUP_CLOUDFLARE.md`.

## Academic

- [ ] Confirm with your **supervisor** that the spec §2 changes are accepted
      (Cloudflare Worker instead of Cloud Functions; no under-18 accounts in v1).
- [ ] Get **ethics approval** if your department requires it for an app that collects wellbeing
      data from students.
- [ ] Check there is **no name conflict** for "MindBuddy" before any app-store release.

## iOS — not possible on the build machine

This project is being built on Linux. The iOS folder exists and stays in step, but building,
running or submitting an iOS app needs:

- [ ] A **Mac** with Xcode.
- [ ] An **Apple Developer account** (paid, for a device build or TestFlight).

Android is fully buildable here, and spec §17 only requires a release build on a real
Android phone.

## Your university

- [ ] Add your university to `app/assets/content/universities.json` — an `id` in
      lower-kebab-case and the `name` exactly as the university writes it. While the list is
      empty the semester setup hides the university row, which is deliberate: a dropdown whose
      only entry is "Other" is not a choice. Nothing else depends on this file.

## Before any app-store release

- [ ] Publish a **web page for data-deletion requests** — both stores require one.
- [ ] Review the Urdu strings with a native speaker. The list, with the doubts already
      identified, is `docs/URDU_REVIEW.md`.

## Try on a real phone (features added 22 December 2026)

- [ ] Turn on reminders, pick a time a few minutes ahead, lock the phone and see that one arrives.
- [ ] Use the microphone in chat, in English and in Urdu.
- [ ] Play a sound, lock the phone, and check that it keeps playing without a click.
- [ ] Build and open the Android app once.
- [ ] Have someone read the new Urdu strings (`docs/URDU_REVIEW.md`).
