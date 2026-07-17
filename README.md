# path-guard

Normalise `PATH` in login shells: drop duplicate entries and warn about
directories that no longer exist. Settings live in
`config/path_guard.json`.

    path-guard --path "$PATH"
