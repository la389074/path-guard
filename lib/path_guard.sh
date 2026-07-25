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
