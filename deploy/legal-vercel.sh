#!/usr/bin/env bash
# Публикует юридические страницы (политика, соглашение) на Vercel как статику —
# эти ссылки указываются в App Store Connect и Google Play.
# Источник текстов один: backend/static/legal. Правите там, затем:
#   bash deploy/legal-vercel.sh
# Страница удаления аккаунта не выкладывается: её форма ходит в API,
# поэтому ссылки на неё ведут на боевой домен.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/backend/static/legal"
DOMAIN="${DOMAIN:-https://tolqyn.asia}"
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

if grep -n "\[[^]]*@[^]]*\]" "$SRC"/privacy*.html "$SRC"/terms*.html; then
  echo "В документах остались плейсхолдеры email — заполните их." >&2
  exit 1
fi

cp "$SRC"/{privacy.html,privacy-en.html,terms.html,terms-en.html,legal.css} "$OUT/"

cat > "$OUT/vercel.json" <<JSON
{
  "cleanUrls": false,
  "redirects": [
    { "source": "/", "destination": "/privacy.html" },
    { "source": "/legal/:file", "destination": "/:file" },
    { "source": "/delete-account.html", "destination": "$DOMAIN/legal/delete-account.html" }
  ]
}
JSON

cd "$OUT"
vercel deploy --prod --yes --project tolqyn-legal --create-if-missing
