{ config, pkgs, lib, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # cachea compinit (evita compaudit + scan completo de fpath en cada terminal)
    completionInit = ''
      autoload -Uz compinit
      for dump in ''${ZDOTDIR:-$HOME}/.zcompdump(N.mh+24); do
        compinit
      done
      compinit -C
    '';

    history = {
      size = 10000;
      path = "${config.xdg.dataHome}/zsh/history";
      ignoreDups = true;
      ignoreSpace = true;
      share = true;
    };

    plugins = [
      { name = "fzf-tab"; src = pkgs.zsh-fzf-tab; }
      { name = "history-substring-search"; src = pkgs.zsh-history-substring-search; }
      { name = "autopair"; src = pkgs.zsh-autopair; }
      { name = "you-should-use"; src = pkgs.zsh-you-should-use; }
    ];

    initContent = lib.mkOrder 900 ''
      export EDITOR=nvim

      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
      zstyle ':completion:*' menu select
    '';
  };
}
