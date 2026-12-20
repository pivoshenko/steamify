# Markdown to Steam

The default direction: a user hands `steamify` a Markdown document and gets Steam markup back, with headings clamped to three levels, inline styles mapped to Steam tags, nested lists and quotes, GitHub pipe tables, links and images, fenced code that protects its contents, and horizontal rules.

## Sub-features

- `m2s-headings` - ATX `#`-`######` and Setext headings to `[h1]`-`[h3]`, deeper levels clamped to `[h3]`
- `m2s-inline` - `**`, `*`, `~~`, `<u>`, inline code, `||spoiler||` to `[b]`, `[i]`, `[strike]`, `[u]`, `[code]`, `[spoiler]`
- `m2s-code-protect` - markup inside inline code or a fenced block is not converted
- `m2s-lists` - nested `-` lists to `[list]`, `1.` lists to `[olist]`, task items to `☑` / `☐`
- `m2s-quotes` - nested `>` to nested `[quote]`
- `m2s-tables` - pipe tables to `[table]` / `[tr]` / `[th]` / `[td]`
- `m2s-links` - inline links, images, autolinks to `[url]` / `[img]`
- `m2s-fences` - a longer fence keeps a shorter nested fence as content
- `m2s-hr` - `---` to `[hr][/hr]`

## How to get to it (user POV)

- `steamify guide.md` - file to stdout
- `steamify < guide.md` or `cat guide.md | steamify` - stdin to stdout
- `steamify guide.md -o guide.txt` - file to file (routing itself is proven in `io-routing.md`)

## Driving it with steamify-verify

Preconditions:

- Baseline from `README.md` holds
- `features/fixtures/guide.md` exercises every sub-feature above and `features/fixtures/guide.steam.txt` is its expected output

- **Stage the fixture.** Run `$V fixture "$ID" guide.md guide.steam.txt`. Both files are in `$SC`
- **Convert from a file.** Run `$V drive "$ID" m2s-file -- guide.md`. Exit `0`, empty `stderr`, Steam markup on `stdout` starting with `[h1]My Game Guide[/h1]`
- **Judge it.** Run `$V expect "$ID" m2s-file guide.steam.txt`. `PASS` proves every sub-feature byte-for-byte. On `FAIL`, the printed unified diff names the construct that changed; report it with the step dir
- **Convert from stdin.** Run `$V drive "$ID" m2s-stdin --stdin guide.md --` then `$V expect "$ID" m2s-stdin guide.steam.txt`. `PASS` proves the stdin entry point produces the same bytes

## Gotchas

- The heading clamp is intentional (Steam has three levels): `####` becomes `[h3]`, not `[h4]`. Do not report it as a bug
- A single-line fenced block renders as `[code]content[/code]` on one line; the fixture's four-backtick block keeps the inner fence lines inside `[code]...[/code]`
- Task markers become the Unicode characters U+2611 and U+2610. Trust `expect`, not a terminal that may substitute glyphs
- A blank `>` line inside a quote (the fixture's `> Quote` / `>` / `> > Nested`) becomes an empty line inside `[quote]`, so the golden shows a blank line between `Quote` and the nested `[quote]`
- The CLI appends a trailing `\n`; the library returns the same text without it. `guide.steam.txt` is the CLI shape
- If a deliberate behavior change lands, regenerate `guide.steam.txt` only after reading the diff and confirming every changed line is intended
