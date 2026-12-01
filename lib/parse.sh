#!/usr/bin/env bash

_parse.line_ints() {
  local words="${1//[!0-9-]/ }" tokens=() token num after
  _parse_ints=()
  IFS=' ' read -ra tokens <<<"$words"

  for token in "${tokens[@]}"; do
    after=0
    while [[ $token =~ -?[0-9]+ ]]; do
      # A "-" directly after a digit separates a range, as in 11-22.
      if ((after)) && [[ $token == -[0-9]* ]]; then
        token="${token#-}"
        continue
      fi
      num="${BASH_REMATCH[0]}"
      token="${token#*"$num"}"
      after=1
      # 10# stops leading zeros from being read as octal.
      if [[ $num == -* ]]; then
        _parse_ints+=("$((-10#${num#-}))")
      else
        _parse_ints+=("$((10#$num))")
      fi
    done
  done
}

parse.ints() {
  local line _parse_ints=()

  while IFS= read -r line || [[ -n $line ]]; do
    _parse.line_ints "$line"
    array.print "${_parse_ints[@]}"
  done
}

parse.int_rows() {
  local line _parse_ints=()

  while IFS= read -r line || [[ -n $line ]]; do
    _parse.line_ints "$line"
    echo "${_parse_ints[*]}"
  done
}

parse.blocks() {
  local line block=''

  while IFS= read -r line || [[ -n $line ]]; do
    if [[ -n $line ]]; then
      block+="${block:+$'\n'}$line"
    elif [[ -n $block ]]; then
      printf '%s\0' "$block"
      block=''
    fi
  done

  [[ -z $block ]] || printf '%s\0' "$block"
}
