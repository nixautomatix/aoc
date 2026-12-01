#!/usr/bin/env bash

declare -a __GRID__PERPENDICULAR_DIRECTIONS=(
  '1 0'
  '0 1'
  '0 -1'
  '-1 0'
)

declare -a __GRID__ALL_DIRECTIONS=(
  "${__GRID__PERPENDICULAR_DIRECTIONS[@]}"
  '1 1'
  '-1 1'
  '1 -1'
  '-1 -1'
)

grid.coord_to_index() {
  local width="$1" x="$2" y="$3"
  printf '%d' "$((y * width + x))"
}

grid.index_to_coord() {
  local width="$1" index="$2"
  printf '%d %d\n' "$((index % width))" "$((index / width))"
}

grid.text_to_grid() {
  local -n __grid_text_to_grid_grid="$1"
  local text="$2" width=0 height=0 c=0 line char

  __grid_text_to_grid_grid=()

  while IFS= read -r line; do
    height=$((height + 1))
    ((width > 0)) || width="${#line}"
    while IFS= read -rd '' -n 1 char; do
      [[ "$char" == $'\n' ]] && continue
      __grid_text_to_grid_grid+=(["$c"]="$char")
      c=$((c + 1))
    done <<<"$line"
  done <<<"$text"

  __grid_text_to_grid_grid+=([width]="$width")
  __grid_text_to_grid_grid+=([height]="$height")
}

_grid.neighbors() {
  local x="$1" y="$2" dir nx ny
  shift 2
  REPLY=()

  for dir; do
    nx=$((x + ${dir% *}))
    ny=$((y + ${dir#* }))
    ((nx >= 0 && nx < __grid_neighbors_grid[width] && ny >= 0 && ny < __grid_neighbors_grid[height])) || continue
    REPLY+=("$nx $ny")
  done
}

grid.perpendicular_neighbors() {
  local -n __grid_neighbors_grid="$1"
  _grid.neighbors "$2" "$3" "${__GRID__PERPENDICULAR_DIRECTIONS[@]}"
}

grid.all_neighbors() {
  local -n __grid_neighbors_grid="$1"
  _grid.neighbors "$2" "$3" "${__GRID__ALL_DIRECTIONS[@]}"
}

grid.find() {
  local -n __grid_find_grid="$1"
  local char="$2" i width="${__grid_find_grid[width]}"

  for ((i = 0; i < width * __grid_find_grid[height]; i += 1)); do
    [[ ${__grid_find_grid[$i]-} != "$char" ]] || printf '%d %d\n' "$((i % width))" "$((i / width))"
  done
}

grid.print() {
  local -n __grid_print_grid="$1"
  local x y row width="${__grid_print_grid[width]}"

  for ((y = 0; y < __grid_print_grid[height]; y += 1)); do
    row=''
    for ((x = 0; x < width; x += 1)); do
      row+="${__grid_print_grid[$((y * width + x))]- }"
    done
    printf '%s\n' "$row"
  done
}

grid.get() {
  local -n __grid_get_grid="$1"
  local x="$2" y="$3" width="${__grid_get_grid[width]}"

  (( x >= 0 && x < __grid_get_grid[width] && y >= 0 && y < __grid_get_grid[height] )) || {
    echo "($x,$y) is out of bounds for grid of size (${__grid_get_grid[width]},${__grid_get_grid[height]})" >&2
    return 1
  }

  printf '%s\n' "${__grid_get_grid["$((y * width + x))"]}"
}

grid.set() {
  local -n __grid_set_grid="$1"
  local x="$2" y="$3" value="$4" width="${__grid_set_grid[width]}"

  (( x >= 0 && x < __grid_set_grid[width] && y >= 0 && y < __grid_set_grid[height] )) || {
    echo "($x,$y) is out of bounds for grid of size (${__grid_set_grid[width]},${__grid_set_grid[height]})" >&2
    return 1
  }
  __grid_set_grid["$((y * width + x))"]="$value"
}
