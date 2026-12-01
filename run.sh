#!/usr/bin/env bash
set -eu
unset PATH
readonly PATH

usage() {
  echo "usage: ${0##*/} <year> <day> [input-file | -]" >&2
  echo "  input defaults to inputs/<year>/dayNN.txt; use - to read stdin" >&2
  exit 2
}

(($# == 2 || $# == 3)) || usage
[[ $1 =~ ^[0-9]{4}$ && $2 =~ ^[0-9]{1,2}$ ]] || usage

root="${BASH_SOURCE[0]%/*}"
[[ $root == "${BASH_SOURCE[0]}" ]] && root=.

printf -v day 'day%02d' "$((10#$2))"
_run_script="$root/years/$1/$day.sh"
_run_input="${3:-$root/inputs/$1/$day.txt}"
[[ $_run_input == - ]] && _run_input=/dev/stdin

[[ -f $_run_script ]] || {
  echo "no solution at $_run_script" >&2
  exit 1
}
[[ -r $_run_input && ! -d $_run_input ]] || {
  echo "cannot read input $_run_input" >&2
  exit 1
}

source "$root/lib/main.sh"
source "$root/lib/array.sh"
source "$root/lib/grid.sh"
source "$root/lib/math.sh"
source "$root/lib/parse.sh"
source "$_run_script"

main "$_run_input"
