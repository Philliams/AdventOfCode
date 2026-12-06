# Advent of Code

Each year is self-contained, with a Makefile, language dependencies, and a
directory for each implemented day.

```text
Makefile
aoc2022/                 Python 3.10
    Makefile
    pyproject.toml
    uv.lock
    .python-version
    utils.py
    day1/
        solution.py
        input.txt
    ...
aoc2025/                 Julia
    Makefile
    Project.toml
    day1/
        part1.jl
        part2.jl
        input.txt
        sample.txt
    ...
```

The 2025 days keep puzzle examples in `sample.txt` next to the solution.
Existing puzzle implementations are preserved, including unfinished solutions.

Run commands from the repo root with GNU Make:

```sh
make deps year=2022
make run year=2022 day=1
make run-all year=2022
make deps year=2025
make run year=2025 day=1 part=2
make run-all year=2025
```

The default year is 2025 and the default day and part are 1. The 2022 scripts
run both parts together; `part` applies only to 2025. Day 12 of 2025 has one part.
There are no automated test suites.

`run-all` runs implemented days in numerical order, stopping on the first error.
For 2025 it runs every available part, including only part 1 for day 12.
For 2022 it runs each day's combined solution. Day 17 is unfinished: its second
part simulates one trillion blocks directly, so a full run will not finish in a
practical amount of time. You can select a subset with, for example,
`make run-all year=2022 N=3` to run days 1 through 3.

The root Makefile delegates to each year's Makefile. You can also run commands
directly, such as `make -C aoc2022 run day=1` or `make -C aoc2025 run day=2 part=1`.
Use `make help` or `make -C aoc2022 help` to list commands.

The 2022 project uses [uv](https://docs.astral.sh/uv/guides/projects/) to manage
Python and its environment. Install uv, then run:

```sh
make deps year=2022
make run year=2022 day=1
```

`make deps` uses `uv sync`; solution commands use `uv run`, so manual environment
activation is unnecessary. Python defaults to 3.10 and NumPy retains its existing
1.23.5 pin. Override the tools with `UV=/path/to/uv` or `JULIA=/path/to/julia`.

The 2026 solutions use OCaml, opam, and Dune. Each day has its own directory:

```text
aoc2026/
    Makefile
    dune-project
    aoc2026.opam
    day1/
        dune
        part1.ml
```

With opam initialized and a compiler switch selected, run:

```sh
make deps year=2026
make build year=2026
make run-part year=2026 day=1 part=1
make run year=2026 day=1
make year=2026
```

You can also run these targets directly with `make -C aoc2026`.
`run` runs all existing parts for the selected day; `run-all` runs days 1 through
`N` (currently 1), stopping on failure. Increase `N` in the year's Makefile as
you add days, or pass it on the command line. `run-day` is a year-local alias for `run`.
Commands use `opam exec` to select the switch environment; no manual environment
activation is required. Use `OPAM=/path/to/opam` if opam is not on your PATH.

To add part 2, create `day1/part2.ml` and change `day1/dune` to:

```lisp
(executables
 (names part1 part2))
```

New days follow the same layout. Keep input files next to their solutions;
executables run from `aoc2026`, so read inputs using paths such as `day1/input.txt`.
The current day 1 part 1 greeting is preserved as a starting point.

To add a year, create `aocYYYY/Makefile`, its language setup, and `dayN/`
directories. The root Makefile discovers year Makefiles automatically; implement
`help`, `deps`, `run`, and `run-all` targets in the new year.
