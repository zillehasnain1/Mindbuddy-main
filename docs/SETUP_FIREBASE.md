# Setting up Firebase

MindBuddy uses two Firebase products and nothing else: **Authentication** (email and password) and
**Cloud Firestore**. Both are free on the **Spark plan**, which needs no payment card.

**Do not enable anything else.** In particular:

- **Cloud Functions** need the Blaze plan and a card. That is why the AI gateway is a Cloudflare
  Worker instead (spec §2). See `docs/SETUP_CLOUDFLARE.md`.
- **Firebase Storage** also moved to requiring Blaze. Photos and voice notes therefore stay on the
  phone, encrypted (spec §11). There is no upload path for them.
- **Analytics and Crashlytics** are forbidden in version 1 (spec §11). Decline them when the
  console offers.

---

## 1. Create the project

1. Go to <https://console.firebase.google.com> and create a project. Name it something like
   `mindbuddy` — the name is visible to nobody but you.
2. When it asks about Google Analytics, **turn it off**.
3. Note the **Project ID** (not the display name). You need it for the Worker too.

## 2. Turn on Email/Password sign-in

Authentication → Sign-in method → Email/Password → Enable.

Leave "Email link (passwordless sign-in)" off — the app uses a password and a verification email.

Authentication → Templates → Email address verification: this is the email new users receive.
Check that the sender name and the wording look like they come from your app and not from a
test project.

## 3. Create Firestore

Firestore Database → Create database.

- Location: pick one close to your users and **write it down** — it cannot be changed afterwards.
  For Pakistan, `asia-south1` (Mumbai) or `asia-southeast1` (Singapore) are the nearest.
- Start in **production mode**. The rules in `firebase/firestore.rules` replace whatever the
  console puts there; they deny everything by default.

## 4. Register the apps and fetch the client config

```bash
cd app
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id> --platforms=android,ios
```

This writes `lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist`.

**These files are not secrets** — they identify your project, they do not grant access to it, and
the equivalent values ship inside every published app. What protects the data is the security
rules, not the secrecy of these files.

They are nevertheless git-ignored in this repository, because they are *your* project's and anyone
cloning this repo should point it at their own. If you want to commit them to your own private
copy, remove those three lines from `.gitignore`.

**Service account keys are a different matter entirely.** Anything downloaded from
Project settings → Service accounts is a real secret and must never be committed. The app does not
need one; only the emulator and admin scripts would, and they can use `firebase login` instead.

## 5. Deploy the security rules

```bash
cd firebase
npm install
npx firebase login
npx firebase deploy --only firestore:rules,firestore:indexes --project <your-project-id>
```

The rules deny everything by default and then allow a signed-in user with a **verified email
address** to read and write only under their own `users/{uid}` document, with every field's type,
range and size checked (spec §11).

Run the tests before deploying, and after any change:

```bash
npm test
```

They cover, for every collection: the owner is allowed, another signed-in user is denied, a signed
-out request is denied, and malformed data is denied.

## 6. Run against the emulators

Day-to-day development should not touch the real project:

```bash
cd firebase
npx firebase emulators:start --only auth,firestore
```

```bash
cd ../app
flutter run --dart-define=APP_ENV=dev
```

In `dev` the app points Auth at `10.2.2:9099` and Firestore at `10.0.2.2:8080` — the address the
Android emulator uses for your machine's localhost. On a real phone, set
`--dart-define=EMULATOR_HOST=<your LAN address>`.

Nothing in `dev` reaches the real project, so you can create and destroy test accounts freely.

---

## What is stored, and what Firestore can see

This matters for the privacy screen, which must not claim more than the code delivers (spec §11).

| Data | Where | Can you, the project owner, read it in the console? |
|---|---|---|
| Email, nickname, settings, exam dates | Firestore | **Yes** |
| Mood, stress, sleep, tags | Firestore | **Yes** |
| Mood notes, journal text, letters, chat history, burnout answers and scores, custom tag names | Firestore, **encrypted on the phone** | **No** — only ciphertext |
| Photos, voice notes | the phone only, encrypted | No |
| Trusted contact | the phone only | No |

The encryption key is generated on the device and kept in the Keychain or Keystore. It is never
uploaded, so there is no way for you, for Google, or for anybody with console access to decrypt
the second row. That also means **there is no recovery** without the user's recovery code, and the
app says so plainly at setup.

## Staying inside the Spark plan

| Quota | Spark limit |
|---|---|
| Firestore document reads | 50,000 a day |
| Firestore document writes | 20,000 a day |
| Firestore deletes | 20,000 a day |
| Stored data | 1 GiB |
| Auth email/password accounts | unlimited |

A single user doing a few check-ins, a journal entry and a chat a day is a handful of writes. The
offline cache is switched on, which also keeps reads down. For a class demo this is not close to
tight.

## Troubleshooting

**`permission-denied` on everything.** Check the email address has been verified — the rules
require `request.auth.token.email_verified`. In the emulator, verification can be forced from the
Auth tab.

**Writes succeed in the emulator but fail against the real project.** The emulator does not
enforce the `email_verified` claim the same way. Run the rules tests, which do.

**`failed-precondition: The query requires an index`.** Add the index to
`firebase/firestore.indexes.json` and deploy it, rather than clicking the link in the error — the
link creates it only in your project and the next person to clone the repo will hit the same wall.
