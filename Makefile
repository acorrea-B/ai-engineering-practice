# Every step runs inside the pinned Python container (containers.mk); nothing runs on the host.
DEV_IMAGE    := docker.io/library/python:3.12.16-slim-bookworm
CACHE_VOLUME := devk-ai-engineering-practice-cache
CACHE_ENV    := -e VENV=/cache/venv
include containers.mk

# EX names one exercise folder, e.g. make try EX=ex02-cosine-top-k
EX ?=

.PHONY: help check fmt-check lint test build try fmt format

## help: list the targets
help:
	@grep -hE '^## ' $(MAKEFILE_LIST) | sed 's/^## /  /'

## check: format check, lint, tests and coverage of the solved exercises (the same as CI)
check:
	$(RUN) sh scripts/check.sh all

## fmt-check: ruff format --check on the solved exercises
fmt-check:
	$(RUN) sh scripts/check.sh format

## lint: ruff check on the solved exercises
lint:
	$(RUN) sh scripts/check.sh lint

## test: tests and the coverage gate of each solved exercise
test:
	$(RUN) sh scripts/check.sh coverage

## build: syntax check of every exercise, solved or not
build:
	$(RUN) python -m compileall -q -x '/\.' .

## try: run the tests of one exercise, solved or not (EX=<folder>)
try:
	$(RUN) sh scripts/check.sh try $(EX)

## fmt: format and auto-fix one exercise (EX=<folder>)
fmt:
	$(RUN) sh scripts/check.sh fix $(EX)

## format: fix one exercise, run the full gate and add it to solved.txt when green (EX=<folder>)
format:
	$(RUN) sh scripts/check.sh solve $(EX)
