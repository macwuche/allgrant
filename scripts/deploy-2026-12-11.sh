#!/bin/bash
# Deploys the show/hide eye toggle on the Resend API Key and Webhook Signing
# Secret fields (Settings > Email Inbox). One view file, markup/JS only --
# no schema change, no new settings, no new permissions.
#
# Run this from the app's docroot on each host.
# Usage: bash deploy-2026-12-11.sh
set -e
BASE="https://raw.githubusercontent.com/macwuche/allgrant/main"
FAIL=0

pull() {
  mkdir -p "$(dirname "$1")"
  curl -sf -o "$1" "$BASE/$1" || { echo "FAILED: $1"; FAIL=1; }
}

echo "== Pulling changed files =="
pull "resources/views/backend/setting/email_inbox.blade.php"

if [ "$FAIL" -ne 0 ]; then
  echo "== One or more pulls FAILED — stopping before optimize:clear. Fix and re-run. =="
  exit 1
fi

echo "== All 1 files pulled clean =="
echo "== Clearing caches (view cache included) =="
php artisan optimize:clear

echo "== Done. Code is live. =="
