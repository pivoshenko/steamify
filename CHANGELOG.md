# Changelog

All notable changes to this project will be documented in this file.

## [2.2.5] - 2026-12-30

### Bug fixes

- [steam] Keep link and image urls literal

### Build

- Update dependencies
- Fail install when uv.lock is stale
- Sync uv.lock with the released version

### CI/CD

- Bump betterleaks to 2.0.3 and zizmor to 1.34.0
- [release] Commit uv.lock with the version bump

### Miscellaneous

- [verify-steamify] Refresh expected fixtures and gotchas
- [assets] Drop unused logo

## [2.2.4] - 2026-12-13

### Build

- Refresh dependencies
- Move to python 3.15

### CI/CD

- [release] Publish to pypi from the prod environment
- [release] Keep the push token out of setup-uv in the tag job
- [release] Install git-cliff from a checksummed archive
- [release] Push with a step-scoped token and pin fetched tools
- Pin third-party actions to commit SHAs
- Standardize workflow input descriptions
- Bump setup-uv to v10.4.2 and runners to the latest images
- [zizmor] Rename the config to zizmor.yaml

### Documentation

- [readme] Drop the license badge and crop the banner
- Standardize contributing, docs, tool links and badges
- [readme] Standardize the badge row
- [readme] Crop the banner canvas to its content
- [readme] Serve a transparent banner that follows the GitHub theme
- [changelog] Put scopes in square brackets

### Miscellaneous

- Drop comments from workflows and justfiles
- [verify] Format the fixtures with prettier
- Format markdown with prettier
- [changelog] Put scopes in square brackets

### Release

- V2.2.4

## [2.2.3] - 2026-12-08

### Bug fixes

- Leave noparse content unconverted in both directions
- [markdown] Convert quote tags that share a line with their content
- [cli] Report an unknown encoding as a single error line

### Build

- [just] Trim the justfile to the base recipe set
- [just] Scan git history for leaks with betterleaks
- [deps] Bump ty to 1.2

### CI/CD

- Add betterleaks secret scan job
- [release] Align gh release create flags

### Design

- [assets] Add the social preview card

### Documentation

- [readme] Center the badges under the social preview card
- [readme] Shrink the social preview card
- Tighten prose and fix stale lines in docs
- Document the audit-leaks recipe
- [agents] Point to the verify-steamify skill
- [agents] Document the noparse protection layer
- [readme] Show the spoiler output of to_markdown

### Miscellaneous

- Add verify-steamify agent skill
- Indent justfile with four spaces in editorconfig
- Align gitignore with github/gitignore templates

### Release

- V2.2.3
- V2.2.3

## [2.2.2] - 2026-11-28

### Build

- [just] Audit the whole repository with zizmor
- [deps] Drop uv-upsync and coverage from dev groups
- [justfile] Add audit-workflows and refresh recipes

### CI/CD

- Harden workflows with zizmor and test python matrix

### Documentation

- Describe workflow audit and python test matrix

### Release

- V2.2.2

## [2.2.1] - 2026-11-20

### Build

- [justfile] Split recipes into package parts
- [deps] Upgrade python dependencies

### CI/CD

- Fold audit into ci and standardize the release

### Release

- V2.2.1

## [2.2.0] - 2026-11-13

### Build

- [deps] Sync uv.lock with pyproject.toml
- [justfile] Add an audit recipe for known dependency vulnerabilities

### Features

- [parser] Support tables and extended Markdown constructs / 支持表格及更多 Markdown 语法

### Release

- V2.2.0

## [2.1.0] - 2026-11-11

### Build

- Standardize the pyproject configuration
- Standardize just recipes
- Drop pyupgrade in favor of ruff
- [deps] Update dependencies
- Add python 3.14 classifier
- Update dependencies
- Bump local python to 3.14
- Update dependencies

### CI/CD

- Pin workflow python to 3.14
- Pin setup-uv to v10.1.0
- Drop label sync in favor of terraform

### Documentation

- Describe the standardized recipes
- Describe format without pyupgrade
- Move agent instructions from CLAUDE.md to AGENTS.md
- Update python version references to 3.14
- Add logo to readme
- Correct python version references
- Rewrite CLAUDE.md from scratch
- Regenerate CLAUDE.md and add AGENTS.md
- Correct release publishing note to trusted publishing
- [release] Drop trusted publishing header comments

### Features

- [cli] Add argparse command-line interface / 新增 argparse 命令行接口

### Miscellaneous

- Drop unused noqa comments
- [assets] Drop svg repo attribution comments
- [assets] Recolor logo to steam blue
- [justfile] Upgrade dependencies on install
- Repository housekeeping
- Symlink AGENTS.md to CLAUDE.md

### Refactor

- [justfile] Standardize recipe names and ordering

### Release

- V2.1.0

## [2.0.1] - 2026-09-04

### Build

- Sync lockfile to 2.0.0

### CI/CD

- Publish to pypi via trusted publishing instead of a token

### Documentation

- Restore per-direction feature lists
- Match package description to the readme overview
- Tighten readme overview and drop round-tripping section
- Trim readme to overview, round-tripping, and usage

### Release

- V2.0.1

## [2.0.0] - 2026-09-04

### Build

- Update dependencies
- Refresh uv.lock
- [deps] Update dependencies
- [deps] Update dependencies
- Sync lockfile to 1.2.4

### CI/CD

- Ignore rules newly stabilized in ruff 0.16
- Drop ruff format --check from lint; suppress more ty rules
- Use uv run pytest for project venv; format example file
- Fix action versions and test recipe failures
- Drop hashFiles guard; move .no-tests sentinel handling into justfile
- Flatten to one job per language
- Bump action versions to latest major
- Standardize workflow to per-language parallel pipelines on ubuntu-24.04-arm

### Documentation

- Document both conversion directions
- Add pull request template
- Regenerate CLAUDE.md
- Document the module docstring convention
- Normalize module and package docstrings
- Normalize heading case in readme, contributing, security
- Strip AI tells and redundant code comments
- Refresh CLAUDE.md for current justfile + CI shape
- [ci] Document required secrets at top of workflow files

### Features

- Add to_markdown for converting Steam markup back to Markdown

### Miscellaneous

- Remove local pull request template
- [deps] Update locked dependencies
- Update dependency lockfile
- Add editorconfig
- [justfile] Use uv lock --upgrade for update, scope pyupgrade to . excluding .venv
- Standardize justfile recipes and refresh CLAUDE.md
- Simplify pytest addopts
- Remove issue templates

### Refactor

- Rename package to steamify and split pipeline by direction

### Release

- V2.0.0

## [1.2.4] - 2026-05-31

### Build

- Sync lockfile to 1.2.3

### Documentation

- Drop license badge from readme
- Drop redundant table of contents
- Simplify pull request template

### Miscellaneous

- Expand gitignore with editors, env, logs

### Release

- V1.2.4

## [1.2.3] - 2026-05-30

### Documentation

- Add features section and rename examples to usage

### Miscellaneous

- Remove unused release recipe stub

### Release

- V1.2.3

## [1.2.2] - 2026-05-30

### Build

- Update dev dependencies
- Update dev dependencies
- Update dev dependencies
- Update dev dependencies

### CI/CD

- Rename labels workflow file to update-labels
- Rename workflow and job for updating labels

### Miscellaneous

- Align repository with hygiene standard
- Add CLAUDE instructions
- Update pyupgrade version in justfile
- Remove invalid file
- Add update command to justfile and CLAUDE.md
- Update .gitignore and remove .python-version

### Style

- Format justfile and .editorconfig indentation

### Release

- V1.2.2

## [1.2.1] - 2026-03-29

### Build

- Remove unused pytest-lazy-fixture, upgrade pytest
- Replace poethepoet with just
- Update dependency specifications
- Update dependencies
- [deps] Bump tornado from 6.5.4 to 6.5.5
- Update dev dependencies

### CI/CD

- Add workflow_dispatch to labels, remove dependabot
- Migrate release to workflow_dispatch with version override
- Consolidate linters and tests into unified CI workflow

### Documentation

- Add CLAUDE.md
- Update badges

## [1.2.0] - 2026-03-08

### Bug fixes

- Update metadata

## [1.1.3] - 2026-03-07

### Build

- [deps] Bump crazy-max/ghaction-github-labeler from 5 to 6
- Update dev dependencies
- Update dev dependencies
- [deps] Bump urllib3 from 2.6.2 to 2.6.3

### Documentation

- Add TOC

### Features

- Replace mypy with ty

### Miscellaneous

- Update chore files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files
- Sync repository standards files

## [1.1.2] - 2026-01-10

### Build

- Update dev dependencies
- Update dev dependencies

### CI/CD

- Upgrade actions

### Documentation

- Update license

## [1.1.1] - 2025-12-15

### Build

- Update dev dependencies
- Update dev dependencies
- Update dev dependencies
- Update dev dependencies

### CI/CD

- Upgrade actions/checkout to v6 in workflows
- Update semantic release action version

### Documentation

- Update notes

### Miscellaneous

- Update CodeCov config

## [1.1.0] - 2025-11-02

### Refactor

- Add type ignores for regex match functions

## [1.0.0] - 2025-11-02

### CI/CD

- Add core components

### Documentation

- Add core components

### Features

- Initial commit

