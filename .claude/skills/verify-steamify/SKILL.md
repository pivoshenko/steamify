---
name: verify-steamify
description: Prove steamify behavior the way a user meets it - build the wheel from the working tree, install it into a throwaway venv, and drive the installed `steamify` console script (and the `to_steam` / `to_markdown` library API) through pipes and files, capturing command, stdout, stderr, exit code and written files as evidence. Use when asked to verify, demo, or confirm a steamify change end to end, beyond `just test`.
---

# Verify Steamify

steamify ships as a PyPI wheel with two surfaces: the `steamify` console script (primary for verification, it is what a user runs) and the `to_steam` / `to_markdown` library API (secondary, driven through the same venv's Python). Both are short-lived, non-interactive filters: there is no server, port, or data dir. "Launch" means building the wheel from the current working tree and installing it into a venv that belongs to one run; every drive is one recorded process invocation.

Do not verify through the repo's `.venv`, `uv run steamify`, or `main()` in-process. The `.venv` holds an editable install and `tests/test_main.py` already covers `main()`; neither proves the built wheel, its entry point, or its metadata.

All commands below run from the repo root. The helper is `.claude/skills/verify-steamify/scripts/steamify-verify`; set `V` to it once:

```bash
V=.claude/skills/verify-steamify/scripts/steamify-verify
RUNS=${STEAMIFY_VERIFY_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/steamify-verify}
```

## Launch

```bash
ID=$($V launch)
```

That uses the Python in `.python-version` (3.14). To exercise the supported floor from `requires-python`, launch a separate run instead with `ID=$($V launch --python 3.10)`; every launch is a new run that needs its own cleanup.

What it does, in order:

- Creates `$RUNS/<ID>/`, where `RUNS` is `${XDG_STATE_HOME:-$HOME/.local/state}/steamify-verify` unless `STEAMIFY_VERIFY_ROOT` overrides it. Runs live outside the repo so they never show up in `git status` and never leak into a locally built sdist (hatchling ignores nested `.gitignore` files)
- `uv build --wheel` from the working tree into `<ID>/env/dist/`, then `uv venv` and `uv pip install` of that wheel into `<ID>/env/venv/`
- Writes `<ID>/evidence/launch.txt` (git HEAD, `git status --short`, wheel sha256, actual Python version, `steamify --version`) and `<ID>/evidence/launch.log`

Ready means: the command prints only the run ID and exits 0, and `$V doctor "$ID"` passes. On failure it exits 2 and names the log to read. The build needs `hatchling` and the venv needs the requested Python, so the first run needs network or a warm uv cache.

Runs are fully isolated from each other and from the user's environment, so several can exist side by side (for example one per Python version). Uncommitted edits to `src/steamify` are included in the wheel: that is the point, the run verifies the working tree.

## Doctor

```bash
$V doctor "$ID"
```

Read-only. Prints one `ok` / `FAIL` line per check and exits 1 if any fails:

- The run's console script exists (a cleaned-up run fails here)
- `steamify --version` matches `version` in `pyproject.toml`
- `import steamify` resolves to the run venv's `site-packages`, not the repo's editable install
- `diff -r` of `src/steamify` against the installed package is empty. A FAIL here means the source changed since launch: relaunch, do not drive a stale wheel

Run it after launch, and again whenever output looks wrong or the source may have moved.

## Drive

The CLI reads stdin when the input argument is omitted or `-`, so an unredirected run blocks on a TTY. The helper always redirects stdin (to `/dev/null` unless `--stdin` is given) and runs with the run's scratch dir as cwd, so relative paths in arguments land there.

```bash
SC=$($V scratch "$ID")                                   # scratch dir, cwd of every step
$V fixture "$ID" guide.md guide.steam.txt                # copy features/fixtures/* into scratch
printf '# Hi\n\n**b**\n' > "$SC/in.md"                    # or write an ad hoc fixture
printf '[h1]Hi[/h1]\n\n[b]b[/b]\n' > "$SC/in.expected.txt"

$V drive "$ID" m2s-file -- guide.md                      # file -> stdout
$V expect "$ID" m2s-file guide.steam.txt                 # byte-exact verdict on that step's stdout
$V drive "$ID" md-stdin --stdin in.md --                 # stdin -> stdout
$V drive "$ID" md-out -- in.md -o out.txt                # file -> file
$V expect "$ID" md-out in.expected.txt scratch-after/out.txt   # verdict on a written file
$V drive "$ID" back --stdin out.txt -- --to-markdown     # reverse direction
$V py "$ID" lib -- -c 'from steamify import to_steam; print(repr(to_steam("**x**")))'
$V py "$ID" module -- -m steamify --version              # python -m entry point
```

- `drive ID NAME [--stdin FILE] -- ARGS...` runs the run venv's `steamify` with `ARGS`
- `py ID NAME [--stdin FILE] -- ARGS...` runs the run venv's `python` with `ARGS` (library API, `-m steamify`)
- `--stdin FILE` is relative to the scratch dir unless absolute
- `expect ID STEP EXPECTED [ACTUAL]` diffs the latest step named `STEP` against `EXPECTED` (relative to scratch unless absolute). `ACTUAL` is a path inside the step dir and defaults to `stdout`. Prints `PASS` and exits 0, or prints `FAIL` plus the unified diff and exits 1
- `fixture ID FILE...` copies checked-in files from `features/fixtures/` into scratch
- Each `drive` / `py` call echoes the step dir, exit code, stdout and stderr, and records them (see Evidence)

Prefer the checked-in fixtures; write ad hoc ones with `printf` or a quoted heredoc (`<<'EOF'`) so the shell does not eat backticks or `$`. Judge outputs with `expect`, never by eyeballing a terminal. Per-feature recipes, fixtures, and expected outputs live in `features/` - start at `features/README.md`.

## Evidence

Everything lands under `$RUNS/<ID>/evidence/` and survives cleanup:

- `launch.txt`, `launch.log` - what was built and installed, from which tree
- `NN-<name>/` per step - `cmd.txt` (cwd, stdin source, argv), `stdin` (copy, if any), `stdout`, `stderr`, `exit_code`, `scratch-before.sha256` / `scratch-after.sha256`, `scratch-after/` (a copy of every file in scratch after the step), and per `expect` call `expect-<file>.expected`, `.diff`, `.result`

Proof standards:

- Drive the installed console script or the installed package's public API, never private helpers or the in-repo `main()`
- A proof pairs the action (`cmd.txt`, `stdin`) with the resulting state (`stdout`, `exit_code`), not just the output
- Side effects are proven from the files: a `-o` write is proven by the file appearing in `scratch-after/` with the expected bytes, and by `stdout` being empty
- Exit code and stderr are part of every proof. Success means exit `0` and empty `stderr`; failure means exit `1` and exactly one `steamify: <message>` line on `stderr`
- Encoding claims are proven with bytes (`xxd` or `od -c` of the written file), not with a terminal rendering
- No mocks: there is no external system to isolate

Report the run ID and the step dirs that back each claim.

## Cleanup

```bash
$V cleanup "$ID"
```

Removes `$RUNS/<ID>/env/` (wheel, venv, scratch) and nothing else: the evidence dir stays. The helper starts no background processes, so there is nothing to kill. Run cleanup after every run, including failed ones. Delete old evidence (`rm -rf "$RUNS/<ID>"`) only when the user asks.

## Helpers

- `scripts/steamify-verify` - the only helper. Subcommands: `launch [--python X.Y]`, `doctor ID`, `scratch ID`, `fixture ID FILE...`, `drive ID NAME [--stdin F] -- ARGS`, `py ID NAME [--stdin F] -- ARGS`, `expect ID STEP EXPECTED [ACTUAL]`, `cleanup ID`. Exit 2 is a usage or setup error from the helper itself. `drive` / `py` exit 0 whenever the step ran, whatever the step's own exit code, which is recorded in `exit_code`; `doctor` and `expect` exit 1 on a failed check
- `features/fixtures/` - input documents and their expected outputs, byte-exact, used by the feature recipes
