# path-guard

A small shell layer that normalises `PATH` for login shells: it removes
duplicate entries, reports directories that no longer exist, and leaves the
surviving order untouched. The motivation is narrow. Long-lived dotfiles
accumulate repeated `export PATH=...` lines, and stale toolchain directories
survive uninstalls long after the compiler is gone.

## Behaviour

- Duplicates collapse to their first occurrence; later copies are dropped.
- Empty segments (from `::` or a trailing `:`) are discarded rather than
  treated as the current directory.
- Entries are compared as literal strings after trimming surrounding spaces.
- Missing directories are reported, never removed, so a temporarily unmounted
  volume does not silently drop out of `PATH`.
- `--strict` turns a missing directory into exit status 1 for use in scripts.
- `--apply` prints the cleaned value on the last line of output.

## Usage

    path-guard --path "$PATH"

Sample output:

    entries before: 9
    entries after:  6
    duplicates:     3
    missing dirs:
      /opt/legacy/bin

Apply the cleaned value inside a profile snippet:

    PATH=$(path-guard --apply --path "$PATH" | tail -n 1)

The snippet in `profile/path_guard.sh` does the same without the subprocess.

## Configuration

`config/path_guard.json` holds the settings read at startup:

    {"strict": false, "required": ["/usr/bin", "/bin"]}

`required` documents the expected layout for reviewers; only `strict`
changes behaviour today. A malformed file produces a warning and the run
continues with defaults.

## Caveats

- The JSON reader calls `python3`; shells without it skip configuration.
- Only the first duplicate wins, so ordering preferences must be set by the
  earliest `export` line.
- Paths containing glob characters are compared literally.

## Tests

    bash tests/test_path_guard.sh
