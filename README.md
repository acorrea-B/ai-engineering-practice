# AI Engineering Practice

Learning AI engineering by solving real problems, not by reading theory first.

Each exercise is a small problem from a banking support assistant: validate what an LLM
returned, find similar documents with embeddings, build a RAG prompt, run a tool-calling
loop, and so on. Every exercise starts with **failing tests**. I solve it on my own (no AI
help), badly first, and improve it until the tests pass.

## How an exercise works

1. `exNN-<topic>/solution.py` has the problem statement and empty functions.
2. `exNN-<topic>/test_solution.py` has the tests. Read them first: they explain half the problem.
3. Solve it, run the tests often, and ask for hints, never for the solution.
4. When it is done, a reviewer probes hidden edge cases and reviews it like a hiring test.
5. When the tests pass, run `make format EX=<folder>`: it formats the code, runs lint, tests
   and coverage, and adds the folder to `solved.txt` only when everything is green.

## Route

| # | Problem | Concept | Status |
|---|---|---|---|
| 01 | Validate the JSON an LLM returned | Structured outputs; the model is not reliable | in progress |
| 02 | Cosine similarity and top-k | Embeddings and semantic search | not started |
| 03 | Split long documents into chunks | Chunk size and overlap | planned |
| 04 | Build a RAG prompt within a token budget | Context window | planned |
| 05 | Measure retrieval quality | Recall@k and MRR | planned |
| 06 | Tool-calling loop with a simulated LLM | How an agent works inside | planned |
| 07 | Retries, timeouts and cost limits | Resilience | planned |
| 08 | Detect prompt injection and sensitive data | Guardrails | planned |

Exercises 01 to 06 use only the Python standard library and a simulated LLM, so the tests
are deterministic and cost nothing.

## Local development

Everything runs in a pinned Podman container (`python:3.12.16-slim-bookworm`); nothing
runs on the host. Install `podman`, then:

```sh
make try EX=ex02-cosine-top-k   # run one exercise's tests (solved or not)
make fmt EX=ex02-cosine-top-k   # format and auto-fix one exercise
make format EX=ex01-parse-llm-json  # fix, full gate, and list in solved.txt when green
make check                      # format, lint, tests and coverage of solved exercises
make help                       # all targets
```

`make check` runs `scripts/check.sh`, the same script CI runs. It only checks the folders
listed in `solved.txt`, because an exercise in progress has failing tests on purpose.
Each solved exercise must reach 90% test coverage.

## LLM used for development

Exercise statements, tests, hints and reviews: Claude Opus 5.5 (`claude-opus-5-5`) in
Claude Code. The solutions are written by hand, without AI help. Task metrics are in
[docs/task-metrics.md](docs/task-metrics.md).
