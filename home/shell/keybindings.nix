{ lib, ... }:
{
  programs.zsh.initContent = lib.mkOrder 1100 ''
    # emacs primero, para que los bindkey siguientes caigan en ese keymap
    bindkey -e

    # historial
    bindkey "^[[A" history-substring-search-up
    bindkey "^[[B" history-substring-search-down

    # inicio / fin / delete
    bindkey "^[[H" beginning-of-line
    bindkey "^[[F" end-of-line
    bindkey "^[[3~" delete-char

    # Ctrl + flechas
    bindkey "^[[1;5D" backward-word
    bindkey "^[[1;5C" forward-word
  '';
}
