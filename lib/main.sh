#!/usr/bin/env bash

set -eu

p1() { echo 'Not yet implemented'; }
p2() { echo 'Not yet implemented'; }

main() {
  local _main_input
  _main_input="$(<"${1:-/dev/stdin}")"
  readonly _main_input

  time p1 <<<"$_main_input"
  echo
  time p2 <<<"$_main_input"
}
