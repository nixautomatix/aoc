# shellcheck shell=bash

product_of_three() {
  local sign="$1" id best n product=1
  local -A count=()

  while IFS= read -r id; do
    count[$id]=$((${count[$id]-0} + 1))
  done

  for ((n = 0; n < 3; n += 1)); do
    best=''
    for id in "${!count[@]}"; do
      if [[ -z $best ]] || ((sign * count[$id] > sign * count[$best])); then
        best=$id
      fi
    done
    product=$((product * best))
    unset "count[$best]"
  done

  echo "$product"
}

p1() {
  product_of_three 1
}

p2() {
  product_of_three -1
}
