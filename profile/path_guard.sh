# shellcheck shell=bash
# Entry snippet for ~/.profile: normalise PATH once per login shell.

PATH_GUARD_LIB="${HOME}/.local/share/path-guard/lib/path_guard.sh"

if [ -r "$PATH_GUARD_LIB" ]; then
    # shellcheck source=../lib/path_guard.sh
    . "$PATH_GUARD_LIB"
    _pg_cleaned=$(pg_dedupe "${PATH:-}")
    PATH="$_pg_cleaned"
    export PATH
    unset _pg_cleaned
    _pg_missing=$(pg_missing "$PATH")
    if [ -n "$_pg_missing" ] && [ -n "${PS1:-}" ]; then
        printf 'path-guard: missing directories\n' >&2
        printf '%s\n' "$_pg_missing" | while IFS= read -r _pg_line; do
            printf '  %s\n' "$_pg_line" >&2
        done
    fi
    unset _pg_missing _pg_line
fi
