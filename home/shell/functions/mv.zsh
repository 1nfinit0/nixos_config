# mv: ignora los orígenes que son el mismo destino
mv() {
  local dest="${@[-1]}"
  local -a sources=()

  for arg in "${@:1:-1}"; do
    [[ "$arg:A" == "$dest:A" ]] && continue
    sources+=("$arg")
  done

  command mv "${sources[@]}" "$dest"
}
