default:
    @just --list

audit: audit-package audit-leaks audit-workflows

check: lint audit test

format: format-package

install: install-package

lint: lint-package

refresh: install update format check

test: test-package

update: update-package

audit-package:
    uv audit --preview-features audit-command

audit-leaks:
    betterleaks git . --no-banner --redact

audit-workflows:
    zizmor .

format-package:
    uv run ruff check --fix .
    uv run ruff format .

install-package:
    uv sync --locked --all-groups --all-extras

lint-package:
    uv run ruff check .
    uv run ty check .

test-package:
    uv run pytest .

update-package:
    uv lock --upgrade
    uvx uv-upsync@latest
