#!/bin/bash
# Deploys the full Email Inbox system to novabridgegrant, which never got
# this rollout (futurenestfund already has all of it -- see email.md
# section 11 progress log). This is the union of everything from all 4
# prior email-inbox deploy scripts, pulled at their CURRENT (latest) content
# so this single script lands the fully up-to-date feature in one pass:
#   1. deploy-email-inbox-system-2026-09-10.sh   -- the base system
#   2. deploy-email-threading-fix-2026-09-10.sh  -- threading/grouped-inbox fix
#   3. deploy-2026-09-10b.sh                     -- double-submit fix + outbound template
#   4. deploy-2026-09-10c.sh                     -- unread/read/thread-count visibility fix
#
# After this script, you still need to (on this same host):
#   1. Apply the schema:
#      php artisan migrate --force --path=database/migrations/2026_09_10_000000_create_email_inbox_tables.php
#   2. Seed the 4 permissions:
#      curl -sfO https://raw.githubusercontent.com/macwuche/allgrant/main/scripts/email-inbox-seed-permissions.php
#      php email-inbox-seed-permissions.php
#   3. Then follow the manual Resend/Cloudflare runbook in email.md section 7
#      for mail.novabridgegrant.org before turning the feature flag on.
#
# Run this from the app's docroot (novabridgegrant only).
# Usage: bash deploy-email-inbox-novabridgegrant-2026-09-30.sh
set -e
BASE="https://raw.githubusercontent.com/macwuche/allgrant/main"
FAIL=0

pull() {
  mkdir -p "$(dirname "$1")"
  curl -sf -o "$1" "$BASE/$1" || { echo "FAILED: $1"; FAIL=1; }
}

echo "== Pulling all email-inbox files (latest state) =="
pull "app/Http/Controllers/Backend/EmailAddressController.php"
pull "app/Http/Controllers/Backend/EmailInboxController.php"
pull "app/Http/Controllers/Backend/SettingController.php"
pull "app/Http/Controllers/ResendInboundWebhookController.php"
pull "app/Http/Kernel.php"
pull "app/Http/Middleware/EnsureEmailInboxEnabled.php"
pull "app/Http/Middleware/VerifyCsrfToken.php"
pull "app/Models/Email.php"
pull "app/Models/EmailAddress.php"
pull "app/Models/EmailAttachment.php"
pull "app/Models/EmailWebhookEvent.php"
pull "app/Services/ResendMailService.php"
pull "assets/backend/js/main.js"
pull "config/purifier.php"
pull "config/setting.php"
pull "database/migrations/2026_09_10_000000_create_email_inbox_tables.php"
pull "database/seeders/PermissionSeeder.php"
pull "resources/views/backend/email_inbox/compose.blade.php"
pull "resources/views/backend/email_inbox/include/__compose.blade.php"
pull "resources/views/backend/email_inbox/include/__compose_form.blade.php"
pull "resources/views/backend/email_inbox/index.blade.php"
pull "resources/views/backend/email_inbox/mail/wrapper.blade.php"
pull "resources/views/backend/email_inbox/show.blade.php"
pull "resources/views/backend/include/__side_nav.blade.php"
pull "resources/views/backend/setting/email_inbox.blade.php"
pull "resources/views/backend/setting/index.blade.php"
pull "routes/admin.php"
pull "routes/web.php"
pull "email.md"

if [ "$FAIL" -ne 0 ]; then
  echo "== One or more pulls FAILED — stopping before optimize:clear. Fix and re-run. =="
  exit 1
fi

echo "== All 29 files pulled clean =="
echo "== Clearing caches (view cache included) =="
php artisan optimize:clear

echo "== Done. Code is live. =="
echo "== NEXT: run the scoped migration, then the permission-seed script -- see the top of this file. =="
