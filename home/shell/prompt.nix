{ pkgs, lib, ... }:
let
  # hook generado en build-time, no en cada terminal
  zoxideInit = pkgs.runCommand "zoxide-init-zsh" { } ''
    ${pkgs.zoxide}/bin/zoxide init zsh > $out
  '';
in
{
  programs.zsh.initContent = lib.mkMerge [
    # tiene que correr ANTES que compinit y todo lo demás
    (lib.mkOrder 500 ''
      if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
        source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
      fi
    '')

    (lib.mkOrder 1000 ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

      source ${zoxideInit}
    '')
  ];
}
