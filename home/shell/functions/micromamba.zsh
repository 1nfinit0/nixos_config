# Micromamba: carga diferida, solo se inicializa la primera vez que lo invocas
micromamba() {
  unfunction micromamba
  eval "$(command micromamba shell hook --shell zsh)"
  micromamba "$@"
}
