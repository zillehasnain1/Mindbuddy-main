# Urdu strings for native-speaker review

Spec §5: "mark Urdu strings for native-speaker review." This is that list. A reviewer should read
the Urdu beside the English and say whether it sounds like a kind friend at university, not like a
translated leaflet.

The file to edit is `app/lib/l10n/app_ur.arb`. Keys must match `app_en.arb` exactly — there is a
test that fails if they drift.

## What to look for

- **Register.** Students in Pakistan mostly speak a mix. Formal literary Urdu will feel cold.
- **Tone on bad days.** Nothing in this app may sound like a lecture or like forced cheer.
- **The mood labels especially.** They are the words a user sees every single day.
- **Length.** Urdu often runs longer than English and the layout is tested at 200% text size, but
  a tab label that wraps is still a problem — these five are the tightest fit in the app.

## Phase 0 strings

| Key | English | Urdu as it stands | Reviewed? |
|---|---|---|---|
| `tabHome` | Home | ہوم | ☐ |
| `tabJournal` | Journal | ڈائری | ☐ |
| `tabBuddy` | Buddy | بڈی | ☐ |
| `tabInsights` | Insights | جائزہ | ☐ |
| `tabCalm` | Calm | سکون | ☐ |
| `moodGreat` | Great | بہت اچھا | ☐ |
| `moodCalm` | Calm | پُرسکون | ☐ |
| `moodMeh` | Meh | ٹھیک ٹھاک | ☐ |
| `moodLow` | Low | دل بجھا ہوا | ☐ |
| `moodStressed` | Stressed | پریشان | ☐ |
| `actionRetry` | Try again | دوبارہ کوشش کریں | ☐ |
| `actionClose` | Close | بند کریں | ☐ |
| `actionCancel` | Cancel | منسوخ کریں | ☐ |
| `actionSave` | Save | محفوظ کریں | ☐ |
| `actionContinue` | Continue | آگے بڑھیں | ☐ |
| `actionGetHelp` | Get help | مدد حاصل کریں | ☐ |
| `errorOffline` | You're offline. Your work is saved on this phone and will sync when you're back. | آپ آف لائن ہیں۔ آپ کا کام اِسی فون میں محفوظ ہے اور رابطہ بحال ہوتے ہی سِنک ہو جائے گا۔ | ☐ |
| `errorChatUnreachable` | Couldn't reach MindBuddy. Your message is saved. Try again. | MindBuddy تک رابطہ نہیں ہو سکا۔ آپ کا پیغام محفوظ ہے۔ دوبارہ کوشش کریں۔ | ☐ |
| `errorSomethingWentWrong` | Something went wrong on our side. Nothing you wrote was lost. | ہماری طرف سے کچھ گڑبڑ ہو گئی۔ آپ کا لکھا ہوا کچھ ضائع نہیں ہوا۔ | ☐ |
| `loading` | One moment… | ایک لمحہ… | ☐ |
| `demoBannerTitle` | Demo mode | ڈیمو موڈ | ☐ |
| `demoBannerBody` | Everything here is sample data. No account, no internet, nothing saved. | یہاں سب کچھ نمونے کا ڈیٹا ہے۔ نہ اکاؤنٹ، نہ انٹرنیٹ، کچھ محفوظ نہیں ہوتا۔ | ☐ |
| `notificationCheckInTitle` | Got 10 seconds for yourself? | اپنے لیے دس سیکنڈ ہیں؟ | ☐ |

Known doubts to put to the reviewer:

- **`tabBuddy` — بڈی.** A transliteration. Is there a warmer Urdu word, or is the English word what
  a student would actually say?
- **`moodMeh` — ٹھیک ٹھاک.** "Meh" is flat and faintly wry. ٹھیک ٹھاک may read as more positive
  than intended.
- **`moodLow` — دل بجھا ہوا.** Possibly too poetic for a button pressed every day.

- **Everything added on 22 December 2026** — keys starting `garden`, `wrapped`, `letters`, `exam`,
  `focus`, `stretch`, `wind`, `sound`, `voice`, `reminders`, `notification`, `lateNight` and
  `privacyRowVoice`. None of it has been read by a native speaker yet.

## Strings that need more than review

These are **not** ordinary translations. A counsellor or psychology teacher must approve them
before any real user sees them, in all three forms — English, Urdu script and Roman Urdu
(spec §8, §13). They are written in later phases and tracked in `docs/OWNER_TODO.md`:

- the fixed crisis message shown when the safety check returns `urgent`;
- the wording of the Support screen and its buttons;
- the crisis phrase list used by the on-phone safety layer, which must cover Roman Urdu spelling
  variants as students actually type them.

Roman Urdu is **not** an interface language — the interface is English or Urdu script only. Roman
Urdu matters for two things: what Buddy replies in, and what the safety phrase list can recognise.
