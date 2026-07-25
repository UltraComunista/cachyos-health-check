#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
SCRIPT="$ROOT/cachyos-health"

bash -n "$SCRIPT"

help=$("$SCRIPT" --help)
grep -q "read-only health check" <<<"$help"

version=$("$SCRIPT" --version)
grep -Eq '^cachyos-health [0-9]+\.[0-9]+\.[0-9]+$' <<<"$version"

set +e
report=$("$SCRIPT" --plain)
status=$?
set -e
((status >= 0 && status <= 2))
grep -q "^CachyOS Health Check" <<<"$report"
grep -q "^System$" <<<"$report"
grep -q "^Storage$" <<<"$report"
grep -q "^Summary$" <<<"$report"
grep -q "No hostname, username, serial number, IP address" <<<"$report"

if grep -Eq 'UUID=|Serial Number:|/home/[^ /]+' <<<"$report"; then
  echo "privacy check failed: report contains a sensitive identifier" >&2
  exit 1
fi

printf 'All tests passed (health exit status: %d).\n' "$status"
