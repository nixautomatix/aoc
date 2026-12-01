# Advent of Code in bash

## Layout

    run.sh                    runs one day
    template.sh               starting point for a new day
    lib/                      shared helpers, loaded for every day
    tests/                    tests for lib/
    years/<year>/dayNN.sh     solutions: define p1 and p2
    inputs/<year>/dayNN.txt   puzzle inputs (gitignored)

## Running

    ./run.sh 2025 1                  # reads inputs/2025/day01.txt
    ./run.sh 2025 1 some-file.txt    # reads another file
    ./run.sh 2025 1 - < some-file    # reads stdin

## New day

    cp template.sh years/2026/day02.sh

Day files have no setup code. `run.sh` unsets `PATH` (so solutions are pure bash), enables `set -eu` and loads `lib/`.
