# shellcheck shell=bash
# Read the JSON settings file without extra dependencies.

pg_config_valid() {
    local file="$1"
    [ -f "$file" ] || return 1
    python3 -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$file" >/dev/null 2>&1
}

pg_config_get() {
    local file="$1"
    local key="$2"
    local fallback="$3"
    if [ ! -f "$file" ]; then
        printf '%s\n' "$fallback"
        return 0
    fi
    python3 - "$file" "$key" "$fallback" <<'PY'
import json
import sys

path, key, fallback = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, ValueError):
    print(fallback)
    raise SystemExit(0)

value = data.get(key, fallback)
if isinstance(value, bool):
    print("true" if value else "false")
elif isinstance(value, list):
    print(":".join(str(item) for item in value))
else:
    print(value)
PY
}
