# Input and Output Routing

A user chooses where text comes from and goes to: a file path or stdin (an omitted argument or `-`) on the way in, stdout (no `-o` or `-o -`) or a file on the way out. The same CLI is reachable as `python -m steamify`, and `--version` / `--help` report what is installed.

## Sub-features

- `io-stdin` - omitted input and `-` both read stdin
- `io-stdout` - omitted `-o` and `-o -` both write stdout
- `io-file-out` - `-o PATH` writes the file and leaves stdout empty
- `io-newline` - non-empty output always ends with exactly one `\n`; empty input gives empty output
- `io-module` - `python -m steamify` behaves like the console script
- `io-version` - `--version` prints `steamify <version>`; `--help` prints usage

## How to get to it (user POV)

- `cat in.md | steamify`, `steamify - < in.md`, `steamify in.md -o -`
- `steamify in.md -o out.txt`
- `python -m steamify in.md`
- `steamify --version`, `steamify --help`

## Driving it with steamify-verify

Preconditions:

- Baseline from `README.md` holds

- **Stage inputs.** Run `printf '# Hi\n\n**b**' > "$SC/in.md"` (no trailing newline, on purpose), `printf '[h1]Hi[/h1]\n\n[b]b[/b]\n' > "$SC/in.expected.txt"`, and `: > "$SC/empty.md"`
- **Omitted input reads stdin.** Run `$V drive "$ID" io-stdin --stdin in.md --` then `$V expect "$ID" io-stdin in.expected.txt`. `PASS`, which also proves the trailing `\n` was added
- **Dash reads stdin, dash writes stdout.** Run `$V drive "$ID" io-dash --stdin in.md -- - -o -` then `$V expect "$ID" io-dash in.expected.txt`. `PASS`
- **File out.** Run `$V drive "$ID" io-file -- in.md -o out.txt` then `$V expect "$ID" io-file in.expected.txt scratch-after/out.txt`. `PASS`, and the step's `stdout` is empty (0 bytes) and `scratch-after.sha256` lists `./out.txt` while `scratch-before.sha256` does not
- **Empty input.** Run `$V drive "$ID" io-empty -- empty.md`. Exit `0` and `stdout` is 0 bytes (no lone newline)
- **Module entry.** Run `$V py "$ID" io-module -- -m steamify in.md` then `$V expect "$ID" io-module in.expected.txt`. `PASS`
- **Version and help.** Run `$V drive "$ID" io-version -- --version`. Exit `0`, `stdout` is `steamify ` plus the `version` from `pyproject.toml`. Run `$V drive "$ID" io-help -- --help`. Exit `0`, `stdout` starts with `usage: steamify`

## Gotchas

- Without `--stdin` the helper feeds `/dev/null`, so a step with no input argument converts an empty document and exits `0` with empty `stdout`. That is not proof of stdin handling; always pass `--stdin` when proving it
- `-o` overwrites an existing file silently; there is no confirmation to drive
- `--version` reads installed metadata, so a stale wheel reports the same number. Doctor's source diff, not the version string, proves freshness
