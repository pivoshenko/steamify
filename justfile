default:
    @just --list

audit: audit-package audit-leaks audit-workflows

audit-package:
    uv audit --preview-features audit-command

audit-leaks:
    betterleaks git . --no-banner --redact

audit-workflows:
    zizmor .

check: lint audit test

format: format-package

format-package:
    uv run ruff check --fix .
    uv run ruff format .

install: install-package

install-package:
    uv sync --all-groups --all-extras

lint: lint-package

lint-package:
    uv run ruff check .
    uv run ty check .

refresh: install update format check

test: test-package

test-package:
    uv run pytest .

update: update-package

update-package:
    uv lock --upgrade
    uvx uv-upsync@latest

