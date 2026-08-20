#!/usr/bin/env bash
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/path_guard.sh
. "$ROOT/lib/path_guard.sh"
# shellcheck source=../lib/path_config.sh
. "$ROOT/lib/path_config.sh"

failures=0

check_equal() {
    label="$1"
    expected="$2"
    actual="$3"
    if [ "$expected" = "$actual" ]; then
        printf 'ok   %s\n' "$label"
    else
        printf 'fail %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual"
        failures=$((failures + 1))
    fi
}

check_equal "dedupe first wins" "/a:/b" "$(pg_dedupe '/a:/b:/a')"
check_equal "dedupe drops empties" "/a:/b" "$(pg_dedupe ':/a::/b:')"
check_equal "dedupe trims spaces" "/a:/b" "$(pg_dedupe ' /a : /b ')"
check_equal "count entries" "3" "$(pg_count '/a:/b:/c')"
check_equal "count skips empties" "2" "$(pg_count '/a::/b')"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/keep"

check_equal "missing finds stale" "$tmp/gone" "$(pg_missing "$tmp/keep:$tmp/gone")"
check_equal "missing empty when clean" "" "$(pg_missing "$tmp/keep")"

printf '{"strict": true}\n' > "$tmp/settings.json"
check_equal "config reads bool" "true" "$(pg_config_get "$tmp/settings.json" strict false)"
check_equal "config fallback" "false" "$(pg_config_get "$tmp/settings.json" verbose false)"
check_equal "config fallback list" "/usr/bin:/bin" "$(pg_config_get "$tmp/settings.json" required '/usr/bin:/bin')"

if [ "$failures" -ne 0 ]; then
    printf '%s checks failed\n' "$failures" >&2
    exit 1
fi
printf 'all checks passed\n'
