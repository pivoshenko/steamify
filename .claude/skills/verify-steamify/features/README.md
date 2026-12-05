# Steamify Verification Map

This directory is the maintained source for verifying the user-facing behavior of steamify. Read this index before driving, then use the matching feature file as the recipe. The harness (launch, doctor, drive, evidence, cleanup) is defined in `../SKILL.md`; this map only says what to drive and what proves it.

## Baseline Preconditions

- A run launched with `ID=$($V launch)` from the repo root, with `V` and `RUNS` set as in `../SKILL.md`
- `$V doctor "$ID"` prints `doctor: worth driving`
- `SC=$($V scratch "$ID")` is set, and fixtures are written there
- Never drive the repo's `.venv`, `uv run steamify`, or a run that doctor rejects

## Driving Conventions

- Every recipe starts from an empty scratch dir unless it says otherwise; fixtures are created by the recipe itself
- Write fixtures with a quoted heredoc (`cat > "$SC/x" <<'EOF'`) or `printf`, never an unquoted heredoc
- Expected outputs are written to scratch as files and compared with `diff`, so the comparison is byte-exact and the expected file lands in the evidence
- The CLI always ends non-empty output with exactly one `\n`; the library API does not add one. Expected files written with a heredoc already end in `\n`, which matches the CLI
- Every command is literal; keep flags and quoting unchanged

## Proof and Skip Reporting

- Each claim cites the run ID and the `evidence/NN-<name>/` step dirs that back it
- CLI proof is `cmd.txt`, `stdout`, `stderr`, `exit_code`, and for `-o` writes the file in `scratch-after/`
- Byte-level claims (encoding, trailing newline) cite `xxd` or `od -c` output, recorded as its own `py` step or quoted from a shell run against `scratch-after/`
- An entry point that could not be driven is reported with the attempted command and the unmet precondition, never as verified through a different entry point
- When a feature's recipe fails, report it as a failure; never loosen the expected output to make it pass. If the failure is a known gap, it is listed in that feature's `Gotchas`

## Feature Entry Contract

Each feature file starts with an H1 title and one paragraph describing the user-visible behavior, then exactly four H2 sections in this order:

1. `Sub-features` - short IDs, one line each
2. `How to get to it (user POV)` - every user entry point
3. `Driving it with steamify-verify` - starts with `Preconditions:`, then labeled bullets pairing each action with an exact command and the observable result
4. `Gotchas` - traps that waste or invalidate a run, including observed behavior that differs from `README.md`

## Features

- [Markdown to Steam](./markdown-to-steam.md) covers the default direction across headings, inline styles, lists, quotes, tables, links, code, and rules
- [Steam to Markdown](./steam-to-markdown.md) covers `--to-markdown`, Steam-only tag passthrough, and round-trip convergence
- [Input and output routing](./io-routing.md) covers stdin, stdout, `-`, files, `-o`, `python -m steamify`, and `--version`
- [Encoding](./encoding.md) covers `-e` / `--encoding` for files and for piped bytes
- [Errors and exit codes](./errors.md) covers missing input, undecodable input, unwritable output, and bad flags
- [Library API](./library-api.md) covers `to_steam` and `to_markdown` imported from the installed wheel
