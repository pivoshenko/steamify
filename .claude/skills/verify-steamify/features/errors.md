# Errors and Exit Codes

When steamify cannot read its input or write its output, the user sees exactly one `steamify: <message>` line on stderr and exit code `1`, with nothing on stdout. Bad command-line usage is argparse's job and exits `2`.

## Sub-features

- `err-missing` - a missing input file
- `err-decode` - input bytes invalid for the chosen encoding
- `err-unwritable` - an output path whose directory does not exist
- `err-usage` - an unknown flag exits `2` with a usage message
- `err-codec` - an unknown `--encoding` name fails with one `steamify:` line before reading any input

## How to get to it (user POV)

- `steamify missing.md`
- `steamify latin1.md` (no `-e`)
- `steamify in.md -o no-such-dir/out.txt`
- `steamify --bogus`
- `steamify -e nope in.md`

## Driving it with steamify-verify

Preconditions:

- Baseline from `README.md` holds

- **Stage inputs.** Run `printf '# Hi\n' > "$SC/in.md"` and `printf 'caf\xe9\n' > "$SC/l1.md"`
- **Missing input.** Run `$V drive "$ID" err-missing -- missing.md`. Exit `1`, `stdout` 0 bytes, `stderr` is exactly `steamify: [Errno 2] No such file or directory: 'missing.md'` plus a newline
- **Undecodable input.** Run `$V drive "$ID" err-decode -- l1.md`. Exit `1`, `stdout` 0 bytes, `stderr` is one line starting `steamify: 'utf-8' codec can't decode byte 0xe9`
- **Unwritable output.** Run `$V drive "$ID" err-unwritable -- in.md -o no-such-dir/out.txt`. Exit `1`, `stdout` 0 bytes, `stderr` is one line `steamify: [Errno 2] No such file or directory: 'no-such-dir/out.txt'`, and `scratch-after.sha256` lists no new file
- **Bad flag.** Run `$V drive "$ID" err-usage -- --bogus`. Exit `2`, `stderr` starts with `usage: steamify` and ends with `unrecognized arguments: --bogus`
- **Unknown codec.** Run `printf 'steamify: unknown encoding: nope\n' > "$SC/codec.expected.txt"`, `$V drive "$ID" err-codec -- -e nope in.md`, and `$V expect "$ID" err-codec codec.expected.txt stderr`. Exit `1` and `PASS`. A `FAIL` showing a Python traceback means the encoding check stopped running before I/O
- **Line count.** For each exit-1 step, `wc -l < "$RUNS/$ID/evidence/<NN>-<step>/stderr"` prints `1`

## Gotchas

- The encoding is checked before stdin is read, so `steamify -e nope` with an interactive stdin fails at once instead of waiting for EOF
- `err-unwritable` happens after a successful read and convert, so it also proves no partial file is left behind; check `scratch-after/` rather than trusting the exit code alone
- Exit `2` from the helper itself (`steamify-verify: ...` on its stderr) is a harness error, not the CLI's usage exit. The CLI's exit code is in the step's `exit_code` file
