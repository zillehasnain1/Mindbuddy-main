#!/usr/bin/env bash
# The release gate from spec §17. It FAILS while any owner-only item is outstanding.
# That is deliberate: the app must not be released with unverified helpline numbers,
# unverified questionnaire wording, unreviewed safety messages or an unchosen model.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

CONTENT="app/assets/content"
fail=0
note() { printf '  %s\n' "$1"; }
bad()  { printf 'BLOCKED  %s\n' "$1"; fail=1; }
ok()   { printf 'ok       %s\n' "$1"; }

have_jq=0
command -v jq >/dev/null 2>&1 && have_jq=1

echo "MindBuddy release check"
echo

# ---- 1. Support contacts: every lastVerified must be set (spec §13) ----
f="$CONTENT/support_pk.json"
if [ ! -f "$f" ]; then
  bad "support contacts file is missing: $f"
elif [ "$have_jq" -eq 1 ]; then
  n_null=$(jq '[.. | objects | select(has("lastVerified")) | select(.lastVerified == null)] | length' "$f")
  n_all=$(jq '[.. | objects | select(has("lastVerified"))] | length' "$f")
  if [ "$n_null" -gt 0 ]; then
    bad "$n_null of $n_all support contacts have lastVerified: null"
    jq -r '.. | objects | select(has("lastVerified")) | select(.lastVerified == null) | "    - \(.name // "unnamed")"' "$f"
    note "The owner must ring each number and set the date. See docs/OWNER_TODO.md."
  else
    ok "all $n_all support contacts have a lastVerified date"
  fi
  # Umang's hours must not claim 24/7 until confirmed (spec §13)
  if jq -e '.. | objects | select(has("hours")) | select(.hours | test("24/7"))' "$f" >/dev/null 2>&1; then
    if ! jq -e '.hoursConfirmed == true' "$f" >/dev/null 2>&1; then
      bad "a contact displays \"24/7\" but hoursConfirmed is not true"
      note "Directories disagree on the Umang helpline's hours. Do not display 24/7 until confirmed."
    fi
  fi
else
  grep -q '"lastVerified": *null' "$f" && bad "support contacts still have lastVerified: null" || ok "support contacts look verified (install jq for the full check)"
fi

# ---- 2. Questionnaire wording verified against the paper (spec §9) ----
f="$CONTENT/cbi_s.json"
if [ ! -f "$f" ]; then
  bad "questionnaire file is missing: $f"
elif [ "$have_jq" -eq 1 ]; then
  if [ "$(jq -r '.wordingVerified // false' "$f")" = "true" ]; then
    ok "CBI-S item wording is marked verified"
  else
    bad "CBI-S wordingVerified is not true — the app is showing draft wording"
    note "Check every item against Campos, Carlotto & Maroco (2013). See docs/OWNER_TODO.md."
  fi
else
  grep -q '"wordingVerified": *true' "$f" && ok "CBI-S wording marked verified" || bad "CBI-S wordingVerified is not true"
fi

# ---- 3. Safety messages reviewed by a counsellor (spec §8) ----
f="$CONTENT/safety_messages.json"
if [ ! -f "$f" ]; then
  bad "safety messages file is missing: $f"
elif [ "$have_jq" -eq 1 ]; then
  if [ "$(jq -r '.reviewedByClinician // false' "$f")" = "true" ]; then
    ok "fixed safety messages reviewed ($(jq -r '.reviewedOn // "date not recorded"' "$f"))"
  else
    bad "safety messages are not marked as reviewed by a counsellor or psychology teacher"
    note "Required before any real user sees them, in English, Urdu script and Roman Urdu."
  fi
else
  grep -q '"reviewedByClinician": *true' "$f" && ok "safety messages reviewed" || bad "safety messages not reviewed"
fi

# ---- 4. Chat model chosen after the comparison (spec §8) ----
f="worker/eval/RESULTS.md"
if [ ! -f "$f" ]; then
  bad "model comparison has not been run — worker/eval/RESULTS.md is missing"
elif ! grep -qiE '^\s*chosen model:' "$f"; then
  bad "worker/eval/RESULTS.md does not record a chosen model"
  note "The owner judges the Urdu and Roman Urdu quality and records the decision."
else
  chosen=$(grep -iE '^\s*chosen model:' "$f" | head -1 | cut -d: -f2- | xargs)
  # A model id, not a note about not having chosen one. Without this, writing
  # "Chosen model: not chosen yet" passes the gate, which is worse than no gate.
  if printf '%s' "$chosen" | grep -qE '^@[a-z0-9]+/[A-Za-z0-9._/-]+$'; then
    ok "chat model chosen: $chosen"
  else
    bad "worker/eval/RESULTS.md has no real model id (found: \"$chosen\")"
    note "It must be a Workers AI id such as @cf/google/gemma-4-26b-a4b-it."
  fi
fi

# ---- 5. No placeholders left in shipped content ----
if git grep -nIE '\bTODO\b|\bFIXME\b|\[placeholder\]|Lorem ipsum' -- 'app/assets/content' >/dev/null 2>&1; then
  bad "placeholder text remains in app/assets/content"
  git grep -nIE '\bTODO\b|\bFIXME\b|\[placeholder\]|Lorem ipsum' -- 'app/assets/content'
else
  ok "no placeholder text in shipped content files"
fi

echo
if [ "$fail" -eq 0 ]; then
  echo "Release check passed."
else
  echo "Release check FAILED. The items above are owner-only — see docs/OWNER_TODO.md."
  echo "This is the intended state until the owner has done them. Do not bypass it."
fi
exit "$fail"
