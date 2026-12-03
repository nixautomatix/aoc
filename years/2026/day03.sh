# shellcheck shell=bash

p1() {
  local input x y s width height squares=0
  local -A grid

  input="$(</dev/stdin)"
  grid.text_to_grid grid "$input"
  width=${grid[width]}
  height=${grid[height]}

  while read -r x y; do
    for ((s = 1; x + s < width && y + s < height; s += 1)); do
      [[ ${grid[$((y * width + x + s))]-} == '#' ]] || continue
      [[ ${grid[$(((y + s) * width + x))]-} == '#' ]] || continue
      [[ ${grid[$(((y + s) * width + x + s))]-} == '#' ]] || continue
      squares=$((squares + 1))
    done
  done < <(grid.find grid '#')

  echo "$squares"
}

p2() {
  local input x y a b n w fd part width height squares=0 workers=8
  local -A grid
  local fds=()

  input="$(</dev/stdin)"
  grid.text_to_grid grid "$input"
  width=${grid[width]}
  height=${grid[height]}

  for ((w = 0; w < workers; w += 1)); do
    exec {fd}< <(
      part=0
      n=0
      while read -r x y; do
        ((n++ % workers == w)) || continue
        for ((a = 1; x + a < width && y + a < height; a += 1)); do
          for ((b = 0; b <= x && y + a + b < height; b += 1)); do
            [[ ${grid[$(((y + b) * width + x + a))]-} == '#' ]] || continue
            [[ ${grid[$(((y + a) * width + x - b))]-} == '#' ]] || continue
            [[ ${grid[$(((y + a + b) * width + x + a - b))]-} == '#' ]] || continue
            part=$((part + 1))
          done
        done
      done < <(grid.find grid '#')
      echo "$part"
    )
    fds[w]=$fd
  done

  for ((w = 0; w < workers; w += 1)); do
    fd=${fds[w]}
    read -r part <&"$fd"
    squares=$((squares + part))
    exec {fd}<&-
  done

  echo "$squares"
}
