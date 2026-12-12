#!/bin/sh
# check.sh - format, lint, tests and coverage of the solved exercises.
#
# The same script runs from the Makefile, from CI and from Factory Harness, so
# the three always check the same thing. Exercises start with failing tests on
# purpose: only the folders listed in solved.txt are checked.
#
# Usage: sh scripts/check.sh <step> [exercise]
#   format    ruff format --check on the solved exercises
#   lint      ruff check on the solved exercises
#   coverage  tests and the coverage gate of each solved exercise
#   all       format, lint and coverage
#   try EX    run the tests of one exercise (in progress or solved), no gate
#   fix EX    format and auto-fix one exercise
#   solve EX  fix one exercise, run the full gate on it and, when it is all
#             green, list it in solved.txt
set -eu

step="${1:-all}"
min="${COVERAGE_MIN:-90}"
venv="${VENV:-/tmp/devtools}"
export PYTHONDONTWRITEBYTECODE=1

case "$step" in
  format | lint | coverage | all | try | fix | solve) ;;
  *) echo "unknown step: $step (format, lint, coverage, all, try, fix, solve)" >&2; exit 2 ;;
esac

# A missing solved.txt must fail: an empty list would pass the gate silently.
if [ ! -f solved.txt ]; then
  echo "solved.txt is missing: it lists the exercises the gate checks" >&2
  exit 1
fi

# Install the pinned dev tools once per requirements-dev.txt version.
if [ ! -x "$venv/bin/python" ] || ! cmp -s requirements-dev.txt "$venv/requirements-dev.txt"; then
  python -m venv "$venv"
  "$venv/bin/pip" install -q --disable-pip-version-check -r requirements-dev.txt
  cp requirements-dev.txt "$venv/requirements-dev.txt"
fi
py="$venv/bin/python"

# grep exits 1 when every line is a comment or blank: that is an empty list, not an error.
solved=$(grep -v -e '^[[:space:]]*#' -e '^[[:space:]]*$' solved.txt || [ $? -eq 1 ])
for ex in $solved; do
  if [ ! -f "$ex/solution.py" ] || [ ! -f "$ex/test_solution.py" ]; then
    echo "solved.txt: $ex has no solution.py and test_solution.py" >&2
    exit 1
  fi
done

need_exercise() {
  if [ -z "${1:-}" ] || [ ! -f "$1/test_solution.py" ]; then
    echo "usage: sh scripts/check.sh $step <exercise folder>, e.g. ex02-cosine-top-k" >&2
    exit 2
  fi
}

run_tests() {
  # Each exercise has its own solution.py: run them one folder at a time.
  ex="$1"
  shift
  (cd "$ex" && COVERAGE_FILE=/tmp/.coverage "$py" -m pytest -q -p no:cacheprovider "$@")
}

format() { [ -z "$solved" ] || "$py" -m ruff format --check $solved; }
lint() { [ -z "$solved" ] || "$py" -m ruff check $solved; }
coverage() {
  for ex in $solved; do
    echo "== $ex"
    run_tests "$ex" --cov=solution --cov-report=term-missing --cov-fail-under="$min"
  done
}

# solve: the same gate as coverage, for one exercise, then the solved.txt entry.
# set -e stops at the first failing step, so a red exercise is never listed.
solve() {
  ex="$1"
  "$py" -m ruff format "$ex"
  "$py" -m ruff check --fix "$ex"
  echo "== $ex"
  run_tests "$ex" --cov=solution --cov-report=term-missing --cov-fail-under="$min"
  if printf '%s\n' $solved | grep -qx "$ex"; then
    echo "$ex is already in solved.txt"
  else
    echo "$ex" >>solved.txt
    echo "All green: $ex added to solved.txt. Commit it with your solution."
  fi
}

case "$step" in
  format | lint | coverage | all)
    [ -n "$solved" ] || echo "No solved exercises yet: run make format EX=<folder> when its tests pass."
    ;;
esac

case "$step" in
  format) format ;;
  lint) lint ;;
  coverage) coverage ;;
  all) format && lint && coverage ;;
  try) need_exercise "${2:-}" && run_tests "$2" ;;
  fix) need_exercise "${2:-}" && "$py" -m ruff format "$2" && "$py" -m ruff check --fix "$2" ;;
  solve) need_exercise "${2:-}" && solve "$2" ;;
esac
