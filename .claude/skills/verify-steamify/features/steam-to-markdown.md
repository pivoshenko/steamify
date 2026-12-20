# Steam to Markdown

With `--to-markdown`, a user turns Steam markup back into Markdown: headings up to `[h6]`, inline tags, links and images, lists with task markers restored, block quotes, tables, and rules, while Steam-only tags pass through untouched. Converting Markdown to Steam, back, and to Steam again converges.

## Sub-features

- `s2m-headings` - `[h1]`-`[h6]` to `#`-`######` (no clamp in this direction)
- `s2m-inline` - `[b]`, `[i]`, `[u]`, `[strike]`, `[code]`, `[spoiler]` to `**`, `*`, `<u>`, `~~`, backticks, `||`
- `s2m-links` - `[url=...]` and `[img]` to Markdown links and images
- `s2m-lists` - `[list]` to `-`, `[olist]` to numbered items, `☑` / `☐` to `[x]` / `[ ]`
- `s2m-blocks` - block and nested `[quote]` to `>` / `> >`, `[table]` to a pipe table, `[hr][/hr]` to `---`
- `s2m-quote-inline` - a one-line `[quote]text[/quote]` to `> text`
- `s2m-passthrough` - `[quote=author]`, `[previewyoutube=...]`, `[noparse]` survive verbatim
- `s2m-noparse` - tags inside `[noparse]` are left alone
- `s2m-roundtrip` - Markdown -> Steam -> Markdown -> Steam returns the first Steam output

## How to get to it (user POV)

- `steamify --to-markdown notes.txt` - file to stdout
- `steamify --to-markdown < notes.txt` - stdin to stdout
- `steamify --to-markdown notes.txt -o notes.md` - file to file

## Driving it with steamify-verify

Preconditions:

- Baseline from `README.md` holds
- `features/fixtures/notes.txt` exercises every conversion sub-feature and `features/fixtures/notes.md` is its expected output

- **Stage the fixtures.** Run `$V fixture "$ID" notes.txt notes.md guide.md`
- **Convert.** Run `$V drive "$ID" s2m-file -- --to-markdown notes.txt`. Exit `0`, empty `stderr`, `stdout` starts with `# Patch Notes`
- **Judge it.** Run `$V expect "$ID" s2m-file notes.md`. `PASS` proves headings, inline tags, links, lists, blocks, and passthrough byte-for-byte
- **Round trip, first leg.** Run `$V drive "$ID" rt-1 -- guide.md -o rt1.txt`. Exit `0`, `rt1.txt` in `scratch-after/`
- **Round trip, back to Markdown.** Run `$V drive "$ID" rt-2 -- --to-markdown rt1.txt -o rt2.md`. Exit `0`
- **Round trip, second leg.** Run `$V drive "$ID" rt-3 -- rt2.md -o rt3.txt` then `$V expect "$ID" rt-3 rt1.txt scratch-after/rt3.txt`. `PASS` proves convergence
- **One-line quote.** Run `printf '[quote]Quoted[/quote]\n' > "$SC/q1.txt"`, `printf '> Quoted\n' > "$SC/q1.expected.md"`, `$V drive "$ID" s2m-quote-inline --stdin q1.txt -- --to-markdown`, and `$V expect "$ID" s2m-quote-inline q1.expected.md`. `PASS`. A `FAIL` showing `[quote]Quoted[/quote]` unchanged means the one-line quote handling regressed
- **Tags inside noparse.** Run `printf '[noparse][b]literal[/b][/noparse]\n' > "$SC/np.txt"`, `cp "$SC/np.txt" "$SC/np.expected.md"`, `$V drive "$ID" s2m-noparse --stdin np.txt -- --to-markdown`, and `$V expect "$ID" s2m-noparse np.expected.md`. `PASS`. A `FAIL` showing `**literal**` means conversion leaked inside `[noparse]`

## Gotchas

- A `[/quote]` only closes a quote that a plain `[quote]` opened, so `[quote=author]text[/quote]` still passes through verbatim. Multi-line `[noparse]` blocks are not protected, only spans that open and close on one line
- `notes.txt` uses only block-form quotes and markdown-only content inside `[noparse]`, so the golden `notes.md` holds no disputed behavior
- Convergence is the guarantee, not identity: `guide.md` and `rt2.md` differ (the clamped `####` heading comes back as `###`, Setext headings come back as `#`, `>>` becomes `> >`, and `|---|` becomes `| --- |`), and that is intended. Compare Steam to Steam, never the Markdown legs
- This direction emits `*italic*` (not `_italic_`), compact pipe tables (`| a | b |`, no column padding), no blank line after a heading unless the Steam source has one, and no bare `>` line between a quote's text and a nested quote. Round-trip legs differ from `guide.md` in these ways too; `notes.md` locks them in
- `--to-markdown` is a flag, not a subcommand; it goes before or after the input path
