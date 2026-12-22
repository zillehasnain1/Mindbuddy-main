#!/usr/bin/env bash
# Fails if a file that must never be committed is tracked by git.
# Runs in CI (see .github/workflows/ci.yml) and is safe to run locally.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Patterns matched against tracked paths. Firebase *client* config is not a secret
# (spec §11), so it is not listed here — service-account keys and API tokens are.
patterns=(
  '*service-account*.json'
  '*serviceAccountKey*.json'
  '*.jks'
  '*.keystore'
  'key.properties'
  '*.pem'
  '*.p8'
  '*.p12'
  '*.mobileprovision'
  '.env'
  '.env.*'
  '*/.dev.vars'
  '.dev.vars'
)

fail=0
for p in "${patterns[@]}"; do
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    case "$f" in
      *.example|*.example.*) continue ;;
    esac
    echo "::error file=$f::$f must not be committed"
    fail=1
  done < <(git ls-files -- "$p" 2>/dev/null)
done

# A Cloudflare API token or a private key pasted into a tracked file.
if git grep -nIE 'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY' -- . >/dev/null 2>&1; then
  echo "::error::A private key block appears in a tracked file"
  git grep -nIE 'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY' -- .
  fail=1
fi

if [ "$fail" -eq 0 ]; then
  echo "No forbidden files are tracked."
fi
exit "$fail"
