#!/bin/sh
# Readiness probe. FreeScout's TrustHosts middleware 403s any request whose
# Host header does not match APP_URL, so probe /login with the public host from
# SITE_URL. X-Forwarded-Proto mirrors SITE_URL's scheme so an https setup
# answers directly instead of redirecting the loopback HTTP probe.
set -eu

url="${SITE_URL:-}"
host=$(printf '%s' "$url" | sed -E 's#^[A-Za-z][A-Za-z0-9+.-]*://##; s#/.*##; s#:[0-9]+$##')
proto=$(printf '%s' "$url" | sed -nE 's#^([A-Za-z][A-Za-z0-9+.-]*)://.*#\1#p')
host="${host:-localhost}"
proto="${proto:-http}"
login="${APP_LOGIN_PATH:-login}"
login="${login#/}"

code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 4 \
  -H "Host: $host" -H "X-Forwarded-Proto: $proto" \
  "http://127.0.0.1:8080/$login" 2>/dev/null) || code=000

case "$code" in
  2??|3??) exit 0 ;;
  *) exit 1 ;;
esac
