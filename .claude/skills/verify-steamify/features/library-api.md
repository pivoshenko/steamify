# Library API

A Python user installs the wheel and imports `to_steam` and `to_markdown` from `steamify`. They are the only public names, they take and return `str`, and they return text without the trailing newline the CLI adds. `steamify.__version__` comes from installed metadata.

## Sub-features

- `lib-exports` - `steamify.__all__` is exactly `["to_markdown", "to_steam"]`
- `lib-to-steam` - `to_steam` matches the CLI's Markdown to Steam output, minus the trailing newline
- `lib-to-markdown` - `to_markdown` matches the CLI's `--to-markdown` output, minus the trailing newline
- `lib-version` - `steamify.__version__` equals the `pyproject.toml` version

## How to get to it (user POV)

- `from steamify import to_steam, to_markdown` in any Python on the venv
- `import steamify; steamify.__version__`

## Driving it with steamify-verify

Preconditions:

- Baseline from `README.md` holds
- The library is reached through `$V py`, which runs the run venv's interpreter with the scratch dir as cwd

- **Stage fixtures.** Run `$V fixture "$ID" guide.md guide.steam.txt notes.txt notes.md`
- **Exports and version.** Run `$V py "$ID" lib-exports -- -c 'import steamify; print(sorted(steamify.__all__)); print(steamify.__version__)'`. Exit `0`, `stdout` is `['to_markdown', 'to_steam']` then the `pyproject.toml` version
- **to_steam.** Run `$V py "$ID" lib-to-steam -- -c 'import pathlib; from steamify import to_steam; print(to_steam(pathlib.Path("guide.md").read_text()))'` then `$V expect "$ID" lib-to-steam guide.steam.txt`. `PASS` (`print` restores the newline the library omits)
- **to_markdown.** Run `$V py "$ID" lib-to-markdown -- -c 'import pathlib; from steamify import to_markdown; print(to_markdown(pathlib.Path("notes.txt").read_text()))'` then `$V expect "$ID" lib-to-markdown notes.md`. `PASS`
- **No trailing newline.** Run `$V py "$ID" lib-newline -- -c 'from steamify import to_steam; print(repr(to_steam("**x**")))'`. `stdout` is `'[b]x[/b]'`

## Gotchas

- `import steamify` fails with `PackageNotFoundError` from a bare source checkout, because `__version__` reads installed metadata. That is why this runs in the run venv, not with `PYTHONPATH=src`
- Private helpers (`steamify.steam._try_convert_*` and friends) are white-box test territory; importing them is not a user path and proves nothing here
