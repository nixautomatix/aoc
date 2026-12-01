#!/usr/bin/env bash

math.abs() {
  local n="$1"
  REPLY=$((n < 0 ? -n : n))
}

math.min() {
  local n
  REPLY="$1"
  for n; do
    REPLY=$((n < REPLY ? n : REPLY))
  done
}

math.max() {
  local n
  REPLY="$1"
  for n; do
    REPLY=$((n > REPLY ? n : REPLY))
  done
}

math.mod() {
  local n="$1" m="$2"
  REPLY=$(((n % m + m) % m))
}

math.gcd() {
  local result=0 n t

  for n; do
    n=$((n < 0 ? -n : n))
    while ((n != 0)); do
      t=$((result % n))
      result=$n
      n=$t
    done
  done

  REPLY=$result
}

math.lcm() {
  local result=1 n

  for n; do
    if ((n == 0)); then
      result=0
      break
    fi
    math.gcd "$result" "$n"
    # shellcheck disable=SC2017 # the division is exact, and going first avoids overflow
    result=$((result / REPLY * n))
    result=$((result < 0 ? -result : result))
  done

  REPLY=$result
}
