# Setting up the Cloudflare Worker

The Worker is MindBuddy's AI gateway. The app never calls a model directly: it sends a Firebase
ID token and a short conversation to the Worker, and the Worker verifies the token, checks the
limits, classifies the message for safety and streams a reply back.

It exists because Cloud Functions for Firebase now require the Blaze plan and a payment card.
Workers and Workers AI have a free allowance that needs neither (spec §2).

**The Worker stores no message text and never logs it.** The only thing it writes down is a
count: a salted hash of the user ID, a UTC date, and how many messages that user has sent today.

---

## What you need

- A Cloudflare account (free). No payment card.
- Node 22 or newer.
- Your Firebase project ID from `docs/SETUP_FIREBASE.md` — do that first.

## 1. Install and sign in

```bash
cd worker
npm install
npx wrangler login
```

`wrangler login` opens a browser and stores a token on your machine. **That token is a secret.**
It lives outside the repository and must never be committed or pasted anywhere.

## 2. Create the D1 database

```bash
npx wrangler d1 create mindbuddy
```

It prints a `database_id`. Put it in `wrangler.jsonc` in place of
`REPLACE_WITH_YOUR_D1_DATABASE_ID`. The ID is not a secret.

Then create the table:

```bash
npm run migrate:local    # for local development
npm run migrate:remote   # for the deployed Worker
```

## 3. Set the project ID and the salt

In `wrangler.jsonc`, replace `REPLACE_WITH_YOUR_FIREBASE_PROJECT_ID` with your real project ID.
It is not a secret — the mobile app carries it too — so it belongs in config.

The salt **is** a secret. Generate one and set it:

```bash
openssl rand -hex 32            # copy the output
npx wrangler secret put USER_ID_SALT
```

For local development, copy `.dev.vars.example` to `.dev.vars` and put the same values there.
`.dev.vars` is git-ignored and must stay that way.

Why a salt: the rate-limit table is keyed by a hash of the Firebase user ID rather than the ID
itself, so if that table ever leaked it could not be joined back to any account without the salt.

## 4. Run it locally

```bash
npm run dev
```

Then point the app at it:

```bash
cd ../app
flutter run --dart-define=APP_ENV=dev --dart-define=WORKER_URL=http://10.0.2.2:8787
```

`10.0.2.2` is how the Android emulator reaches your machine's localhost. On a real phone on the
same Wi-Fi, use your machine's LAN address instead.

Check it is alive:

```bash
curl http://127.0.0.1:8787/health     # => {"ok":true}
```

## 5. Deploy

```bash
npm run deploy
```

Wrangler prints the URL, something like `https://mindbuddy.<your-subdomain>.workers.dev`. Pass it
to the release build:

```bash
cd ../app
flutter build apk --release \
  --dart-define=APP_ENV=prod \
  --dart-define=WORKER_URL=https://mindbuddy.<your-subdomain>.workers.dev
```

---

## The free allowances you are working inside

Measured figures go in `docs/TEST_REPORT.md`; these are the published limits (spec §8, §18).

| Allowance | Limit | What happens when it runs out |
|---|---|---|
| Workers AI | 10,000 neurons a day, resetting at 00:00 UTC (05:00 in Pakistan) | The Worker returns `service_limit` and the app shows a kind message and keeps Support visible |
| Workers requests | 100,000 a day | Requests are rejected by Cloudflare |
| Workers CPU | 10 ms a request (waiting on the network does not count) | Keep parsing light — that is why the Worker does almost nothing but stream |
| D1 | generous on the free plan for a table this small | — |

A reply is estimated at roughly 900 input and 150 output tokens, about 12 neurons, which works out
near 800 replies a day. **Measure the real figure and record it** — the estimate is not a promise.

## Endpoints

### `GET /health`

```json
{ "ok": true }
```

No auth. Used by uptime checks and by you, to see the Worker is up.

### `POST /v1/chat`

Header: `Authorization: Bearer <Firebase ID token>`

```json
{
  "messages": [{ "role": "user", "content": "..." }],
  "context": {
    "mood": "low",
    "stress": 7,
    "examInDays": 3,
    "localHour": 23,
    "preferredLanguage": "auto"
  }
}
```

At most the last 10 messages, each at most 1,000 characters, 6,000 characters in total, and the
last one must be from the user. Unknown roles are rejected, so the app cannot slip in a system
message and change the rules.

**The body never contains a name, an email address, a user ID, a university, journal text or
burnout scores.** The user ID comes from the verified token, not from the body.

The response is a stream of server-sent events:

| Event | Data |
|---|---|
| `meta` | `{ "tone": "...", "safety": "none\|concern\|urgent", "remaining": 29 }` |
| `delta` | `{ "text": "..." }` |
| `done` | — |
| `error` | `{ "code": "..." }` |

Error codes: `unauthorized`, `invalid_request`, `user_limit`, `service_limit`, `unavailable`.

## How a token is checked

The Worker verifies the Firebase ID token itself, with `jose` against Google's published keys
(cached), and requires all of:

- RS256, and a signature that verifies against a current Google key;
- `aud` equal to the Firebase project ID;
- `iss` equal to `https://securetoken.google.com/<project-id>`;
- not expired;
- a non-empty `sub`;
- the email address verified.

Anything else is `unauthorized`. No part of the token is logged.

## Troubleshooting

**`unauthorized` on every request.** Check `FIREBASE_PROJECT_ID` matches the project the app
signs in to, and that the account's email address has been verified.

**`service_limit` in the evening.** The Workers AI allowance resets at 00:00 UTC, which is 05:00
in Pakistan — so a day of heavy testing runs out late at night. This is expected on the free plan.

**Nothing in the logs.** That is deliberate. Only status, duration and error code are recorded.
If you need to debug message handling, do it locally with `npm run dev`, and do not add logging of
bodies or model output to the deployed Worker.
