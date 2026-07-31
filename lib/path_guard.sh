# shellcheck shell=bash
# PATH normalisation helpers shared by the CLI and the profile entry.

pg_trim() {
    local value="$1"
    value=${value#"${value%%[![:space:]]*}"}
    value=${value%"${value##*[![:space:]]}"}
    printf '%s\n' "$value"
}

pg_dedupe() {
    local remaining="$1"
    local out=""
    local entry
    while [ -n "$remaining" ]; do
        entry=${remaining%%:*}
        if [ "$entry" = "$remaining" ]; then
            remaining=""
        else
            remaining=${remaining#*:}
        fi
        entry=$(pg_trim "$entry")
        [ -n "$entry" ] || continue
        case ":$out:" in
            *":$entry:"*) continue ;;
        esac
        if [ -n "$out" ]; then
            out="$out:$entry"
        else
            out="$entry"
        fi
    done
    printf '%s\n' "$out"
}

pg_count() {
    local remaining="$1"
    local count=0
    local entry
    while [ -n "$remaining" ]; do
        entry=${remaining%%:*}
        if [ "$entry" = "$remaining" ]; then
            remaining=""
        else
            remaining=${remaining#*:}
        fi
        entry=$(pg_trim "$entry")
        [ -n "$entry" ] || continue
        count=$((count + 1))
    done
    printf '%s\n' "$count"
}

pg_missing() {
    local remaining="$1"
    local entry
    while [ -n "$remaining" ]; do
        entry=${remaining%%:*}
        if [ "$entry" = "$remaining" ]; then
            remaining=""
        else
            remaining=${remaining#*:}
        fi
        entry=$(pg_trim "$entry")
        [ -n "$entry" ] || continue
        if [ ! -d "$entry" ]; then
            printf '%s\n' "$entry"
        fi
    done
}

pg_report() {
    local original="$1"
    local cleaned="$2"
    local missing_list="$3"
    local before after removed
    before=$(pg_count "$original")
    after=$(pg_count "$cleaned")
    removed=$((before - after))
    printf 'entries before: %s\n' "$before"
    printf 'entries after:  %s\n' "$after"
    printf 'duplicates:     %s\n' "$removed"
    if [ -n "$missing_list" ]; then
        printf 'missing dirs:\n'
        printf '%s\n' "$missing_list" | while IFS= read -r line; do
            printf '  %s\n' "$line"
        done
    else
        printf 'missing dirs:   none\n'
    fi
}
