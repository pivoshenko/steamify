# CI/CD

This file owns the GitHub Actions workflows: what CI checks on each change, and how a release is tagged, published as a GitHub Release and uploaded to [PyPI](https://pypi.org). The local commands those workflows run, and the pull request gate, are in [`CONTRIBUTING.md`](../../CONTRIBUTING.md).

## Workflows

Workflows live in `.github/workflows`:

| Workflow | Trigger | What it does |
| --- | --- | --- |
| CI | Push to `main`, pull requests, `workflow_dispatch` | Four jobs on `ubuntu-26.04-arm`: `ci-package` and `test-package` each install [`just`](https://github.com/casey/just) and [uv](https://docs.astral.sh/uv) and the project dependencies, then run the `*-package` recipes. `ci-package` pinned to Python 3.15 lints and type-checks the project and audits the locked dependencies; `test-package` runs the tests as a matrix over Python 3.10, 3.11, 3.12, 3.13, 3.14 and 3.15, so the `requires-python` floor is exercised; `ci-leaks` checks out the full history, installs `just` and the pinned [betterleaks](https://github.com/betterleaks/betterleaks) release, verifies its SHA-256 and runs `just audit-leaks`; `ci-workflows` audits the workflows with [zizmor](https://github.com/zizmorcore/zizmor) |
| Release | `workflow_dispatch` (optional `version` input) | Three chained jobs on `ubuntu-26.04-arm`: `tag` takes the version from the `version` input (must be `MAJOR.MINOR.PATCH`) or derives the next one from the commit history with [git-cliff](https://github.com/orhun/git-cliff), bumps the project version, regenerates `CHANGELOG.md` and pushes the release commit and its tag to `main`, then uploads the release notes as the `notes` artifact; `release` (needs `tag`) publishes the GitHub Release with those notes through `gh release create`; `publish-pypi` (needs `tag` and `release`) builds the package and uploads it to PyPI via trusted publishing |
