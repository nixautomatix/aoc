#!/usr/bin/env bash

array.print() {
  (($# == 0)) || printf '%s\n' "$@"
}

array.min2() {
  (($1 < $2)) && echo "$1" && return
  echo "$2"
}

_int.insertion_sort() {
  local left="$1" right="$2" i j value

  for ((i = left + 1; i <= right; i += 1)); do
    value="${_sort_arr[i]}"
    j=$((i - 1))
    while ((j >= left && _sort_arr[j] > value)); do
      _sort_arr[j + 1]="${_sort_arr[j]}"
      j=$((j - 1))
    done
    _sort_arr[j + 1]="$value"
  done
}

_int.merge() {
  local l="$1" m="$2" r="$3"
  local left=("${_sort_arr[@]:l:m-l+1}") right=("${_sort_arr[@]:m+1:r-m}")
  local i=0 j=0 k="$l"

  while ((i < ${#left[@]} && j < ${#right[@]})); do
    if ((left[i] <= right[j])); then
      _sort_arr[k]="${left[i]}"
      ((i += 1))
    else
      _sort_arr[k]="${right[j]}"
      ((j += 1))
    fi
    ((k += 1))
  done

  while ((i < ${#left[@]})); do
    _sort_arr[k]="${left[i]}"
    ((k += 1))
    ((i += 1))
  done

  while ((j < ${#right[@]})); do
    _sort_arr[k]="${right[j]}"
    ((k += 1))
    ((j += 1))
  done
}

_int.min_run() {
  local len="$1" r=0

  while ((len >= 32)); do
    r=$((r | (len & 1)))
    len=$((len >> 1))
  done
  echo $((len + r))
}

array.sort() {
  local _sort_arr=()
  mapfile -t _sort_arr

  local len="${#_sort_arr[@]}" min_run i size left mid right
  min_run="$(_int.min_run "$len")"

  for ((i = 0; i < len; i += min_run)); do
    _int.insertion_sort "$i" "$((i + min_run < len ? i + min_run - 1 : len - 1))"
  done

  for ((size = min_run; size < len; size *= 2)); do
    for ((left = 0; left < len; left += 2 * size)); do
      mid=$((left + size - 1))
      right=$((left + 2 * size < len ? left + 2 * size - 1 : len - 1))
      if ((mid < right)); then
        _int.merge "$left" "$mid" "$right"
      fi
    done
  done

  array.print "${_sort_arr[@]}"
}

array.sum() {
  local result=0 i

  while read -r i || [[ -n "$i" ]]; do
    result=$((result + i))
  done

  echo "$result"
}

array.from_bytes() {
  local LC_ALL=C byte

  while IFS= read -rd '' -n1 byte; do
    [[ "$byte" == $'\n' ]] && byte=''
    printf '%s\n' "$byte"
  done
}

array.combinations() {
  local k="$1" arr=()
  mapfile -t arr

  local n="${#arr[@]}" i j
  ((k > 0 && k <= n)) || return 0

  local idx=() combo=()
  for ((i = 0; i < k; i += 1)); do
    idx[i]=$i
    combo[i]="${arr[i]}"
  done

  while true; do
    printf '%s\n' "${combo[*]}"

    for ((i = k - 1; i >= 0; i -= 1)); do
      ((idx[i] == n - k + i)) || break
    done
    ((i >= 0)) || return 0

    idx[i]=$((idx[i] + 1))
    combo[i]="${arr[idx[i]]}"

    for ((j = i + 1; j < k; j += 1)); do
      idx[j]=$((idx[j - 1] + 1))
      combo[j]="${arr[idx[j]]}"
    done
  done
}
