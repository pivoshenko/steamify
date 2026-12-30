# AGENTS.md

`steamify` is a published [PyPI](https://pypi.org) library that converts Markdown to Steam's BBCode-style markup and
back, exposing exactly two public functions, `to_steam` and `to_markdown`. `src/steamify/__main__.py`
exposes the same pair as the `steamify` console script (also `python -m steamify`), and is I/O only.
`README.md` lists the supported constructs.

## Docs

- `CONTRIBUTING.md` - requirements and setup, the [`just`](https://github.com/casey/just) command table, branch and commit conventions, and the pull request gate
- `docs/deployment/ci_cd.md` - the CI and Release workflows: what each job checks, and how a version is tagged, released and published to PyPI

## Constraints

- **Zero runtime dependencies is a product constraint, not an accident.** Everything is built on `re`
  and the standard library. Do not add a runtime dependency without the maintainer asking for one
- **`requires-python = ">=3.10"` is the supported floor**, even though `.python-version` pins
  3.15. CI lints on 3.15 and runs the tests on every minor from 3.10 to 3.15 (`UV_PYTHON` from setup-uv
  overrides `.python-version`). `just format` enforces it through [ruff](https://docs.astral.sh/ruff)'s pyupgrade rules
- **Run `just check` before proposing a change is done** (`just --list` for the rest). Type checking
  is [ty](https://docs.astral.sh/ty), not [mypy](https://github.com/python/mypy)
- **Never hand-edit `version` in `pyproject.toml` or `CHANGELOG.md`.** The Release workflow
  (`workflow_dispatch` only) derives both from the commit history with [git-cliff](https://github.com/orhun/git-cliff)
- Ruff runs `select = ["ALL"]` - assume a new rule will fire and run `just format` before `just lint`
- `just format`, `just lint` and `just test` all run through `uv run` (project venv), so the versions
  pinned in `[dependency-groups]` are the ones that run
- Coverage is reported, not gated - there is no `fail_under`, so `term-missing` output blocks nothing
- **`__main__.py` is a text-in/text-out shim, not a third pipeline.** Conversion logic belongs in
  `steam.py` / `markdown.py`; `main(argv=None) -> int` only reads, converts, writes, and returns an
  exit code. `--encoding` governs the files **and** stdin/stdout, which is why stdin/stdout go
  through `sys.stdin.buffer` / `sys.stdout.buffer` instead of the text layers
- `__init__.py` sets `__version__` from `importlib.metadata.version("steamify")`, so the package must
  be installed (editable is fine) for import to work

## Invariants

`steam.py` (Markdown -> Steam) and `markdown.py` (Steam -> Markdown) are deliberate mirror images of
each other. When editing one, check whether the other needs the symmetric change.

- **The `_try_convert_*` contract** - each returns `True` if it consumed the line and `False` if it
  did not apply, and `_process_line` relies on that to short-circuit. Order matters: in `markdown.py`
  the chain is a single `or` expression, and code-block detection must come first so markup inside a
  `[code]` block is never interpreted
- **The `@@CODE{n}@@` sandwich** - inside `_convert_inline_elements`, `_convert_inline_code_spans`
  pulls every code span out and leaves a sentinel, the other inline conversions run on the
  sentinel-bearing text, then `_render_inline_code_spans` substitutes the originals back wrapped in
  the target syntax. This is what stops `**bold**` inside `` `code` `` from being mangled, so any new
  inline conversion must be inserted **between** the extract and render steps or code spans stop
  being protected. `[noparse]...[/noparse]` spans get the same treatment one layer further out
  (`_protect_noparse_spans` before the code-span extract, `_restore_noparse_spans` after the render), so
  their content is never converted in either direction. In `steam.py` the link, image and autolink
  converters also swap each URL for `@@URL{n}@@`, so emphasis rules never rewrite a destination
- **`list_stack` diverges between the modules** - it is a `list[tuple[str, int]]` in both, but the
  second element is the source indent width in spaces in `steam.py`, used to decide
  open/close/dedent, and the running item counter in `markdown.py`, used to number `[olist]` entries

### Deliberate Asymmetries

These look like bugs but are intended; tests lock them in:

- `to_steam` clamps headings to h1-h3 because Steam only supports three heading levels, while
  `to_markdown` maps `[h1]`-`[h6]` to `#`-`######`
- Steam-only tags with no Markdown equivalent pass through verbatim rather than being stripped - see
  `test_unmappable_tags_pass_through`
- The round-trip guarantee is convergence, not identity: `to_steam(to_markdown(steam)) == steam`
  after the first pass, enforced by `test_round_trip_is_stable`. Markdown -> Steam -> Markdown is not
  required to return the original string

## Adding a New Construct

1. Add the compiled pattern to the `_PATTERN_*` block at the top of the module, not inline in a
   function
2. Block-level: write another `_try_convert_*` and insert it at the right position in the
   `_process_line` chain, never ahead of code-block detection
3. Inline: add the conversion between the extract and render halves of `_convert_inline_elements`
4. Make the symmetric change in the sibling module, or establish why it does not apply
5. Add cases to the existing `test_complex_scenarios` / `test_edge_cases` parametrize blocks

## Tests

The suite is **white-box**: private functions are imported directly by name and tested individually,
alongside end-to-end `to_steam` / `to_markdown` cases. Renaming a private helper breaks tests, which
is intentional. Heavy use of `@pytest.mark.parametrize` with `(input, expected)` tuples - add cases
to an existing parametrize list rather than writing a new test function when the shape fits.

`tests/test_main.py` covers the CLI by calling `main()` directly rather than spawning subprocesses:
stdin/stdout, file to file, `--to-markdown`, `--encoding`, and the exit-1 error path.

End-to-end proof against the built wheel lives in the `verify-steamify` skill
(`.claude/skills/verify-steamify/`): it builds and installs the wheel into a throwaway venv, drives the
real `steamify` script, and keeps evidence outside the repo under
`${XDG_STATE_HOME:-~/.local/state}/steamify-verify/`.
