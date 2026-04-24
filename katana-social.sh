#!/usr/bin/env bash
# katana-social — crawl for social engineering attack surfaces
# Usage: katana-social.sh -u URL [-d depth] [-o output.txt]
set -euo pipefail

URL=""
DEPTH=2
OUT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -u) URL="$2"; shift 2 ;;
    -d) DEPTH="$2"; shift 2 ;;
    -o) OUT="$2"; shift 2 ;;
    *) shift ;;
  esac
done

[[ -z "$URL" ]] && echo "Usage: $0 -u URL [-d depth] [-o output.txt]" && exit 1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="${SCRIPT_DIR}/katana"
[[ ! -f "$BIN" ]] && BIN="$(command -v katana 2>/dev/null || true)"
[[ -z "$BIN" ]] && echo "[!] katana binary not found. Run: go build ./cmd/katana/" && exit 1

TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT

echo "[*] Crawling $URL (depth $DEPTH)..."
"$BIN" -u "$URL" -depth "$DEPTH" -silent -jc 2>/dev/null > "$TMP" || true

echo ""
echo "[OPEN REDIRECT PARAMS]"
grep -iP '[?&](next|redirect|return|url|goto|target|redir|destination|back|continue|forward|location|path)=' "$TMP" || echo "  none found"

echo ""
echo "[OAUTH/AUTH ENDPOINTS]"
grep -iP '/(oauth|auth|login|signin|sso|callback|authorize|token)' "$TMP" || echo "  none found"

echo ""
echo "[ALL CRAWLED URLS: $(wc -l < "$TMP")]"

if [[ -n "$OUT" ]]; then
  cp "$TMP" "$OUT"
  echo "[*] Full crawl saved to $OUT"
fi
