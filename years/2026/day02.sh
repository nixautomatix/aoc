# shellcheck shell=bash

p1() {
  local -A position=([r]=0 [o]=1 [y]=2 [g]=3 [b]=4 [v]=5)
  local program colors color here=0 total=0

  read -r program
  colors="${program//?/& }"

  for color in $colors; do
    total=$(((position[$color] - here + 5) % 6 + 1 + total))
    here=${position[$color]}
  done

  echo "$total"
}

p2() {
  local order=roygbv program only counts=() remaining here=0 total=0 c k

  read -r program
  for ((c = 0; c < 6; c += 1)); do
    only="${program//[!${order:c:1}]/}"
    counts[c]=${#only}
  done

  for ((remaining = ${#program}; remaining > 0; )); do
    for ((k = 0; k < 6; k += 1)); do
      c=$(((here - k + 6) % 6))
      ((counts[c] > 0)) && break
    done
    total=$((total + 6 - k + 6 * (counts[c] - 1)))
    remaining=$((remaining - counts[c]))
    counts[c]=0
    here=$c
  done

  echo "$total"
}
