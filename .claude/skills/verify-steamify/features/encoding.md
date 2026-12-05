# Encoding

`-e` / `--encoding` sets the codec for reading and writing alike, and it covers piped stdin and stdout bytes as well as files, so a latin-1 document converts through a pipe without mojibake. The default is UTF-8.

## Sub-features

- `enc-default` - UTF-8 in and out when no flag is given
- `enc-file` - `-e latin-1 in.md -o out.txt` reads and writes latin-1 bytes
- `enc-pipe` - `-e latin-1` applies to stdin and stdout bytes too
- `enc-reject` - a non-UTF-8 file without the flag fails cleanly (proven in `errors.md`)

## How to get to it (user POV)

- `steamify -e latin-1 guide.md -o guide.txt`
- `steamify --encoding latin-1 < guide.md > guide.txt`

## Driving it with steamify-verify

Preconditions:

- Baseline from `README.md` holds

- **Stage a latin-1 file.** Run `printf '**caf\xe9**\n' > "$SC/l1.md"` and `printf '[b]caf\xe9[/b]\n' > "$SC/l1.expected.txt"`. Both contain the single byte `0xe9`, which is invalid UTF-8 here
- **File to file.** Run `$V drive "$ID" enc-file -- -e latin-1 l1.md -o l1.txt` then `$V expect "$ID" enc-file l1.expected.txt scratch-after/l1.txt`. `PASS` proves the written bytes are latin-1 (`0xe9`), not UTF-8 (`0xc3 0xa9`)
- **Pipe.** Run `$V drive "$ID" enc-pipe --stdin l1.md -- --encoding latin-1` then `$V expect "$ID" enc-pipe l1.expected.txt`. `PASS` proves stdin and stdout honor the flag
- **Default UTF-8.** Run `printf '**caf\xc3\xa9**\n' > "$SC/u8.md"`, `printf '[b]caf\xc3\xa9[/b]\n' > "$SC/u8.expected.txt"`, `$V drive "$ID" enc-default --stdin u8.md --`, and `$V expect "$ID" enc-default u8.expected.txt`. `PASS`

## Gotchas

- `printf` interprets `\xe9` in bash and zsh; if a shell writes the literal characters instead, check with `xxd "$SC/l1.md"` that the file holds `e9`
- Do not judge encodings by looking at terminal output; the terminal decodes as UTF-8 and shows a replacement glyph for valid latin-1. `expect` compares raw bytes
- An unknown codec name such as `-e nope` exits `1` with `steamify: unknown encoding: nope` before any input is read. `errors.md` drives it as `err-codec`
