# Agent notes

## Fish aliases

Aliases are fish functions. Fish does not source `config/fish/functions/` at startup: it autoloads a function only from a file named after it, so `oc` is found only in `functions/oc.fish`. A function defined in a file with any other name is missing in a fresh shell and appears only after `reload`.

A new alias therefore goes in one of two places:

1. Its own file, `config/fish/functions/<name>.fish`, holding exactly that function. Fish loads it on first use. `c`, `n`, and `tm` are stored this way.
2. A file grouped by tool in `config/fish/conf.d/`, such as `docker.fish`, `ruby.fish`, or `opencode.fish`. Fish sources these at every startup, so one file can hold several functions.

Ask the user which of the two to use before adding an alias. Do not put several functions in one file under `functions/`.

Both directories are linked file by file into `~/.config/fish/`. After adding, moving, or removing a file, run `mise dotfiles apply` and delete any symlink left dangling in `~/.config/fish/`.
