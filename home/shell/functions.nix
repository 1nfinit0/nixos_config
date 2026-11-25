{ lib, ... }:
{
  home.sessionVariables.MAMBA_ROOT_PREFIX = "$HOME/.local/share/micromamba";

  programs.zsh.initContent = lib.mkOrder 1200 (
    lib.concatStringsSep "\n" (map builtins.readFile [
      ./functions/mv.zsh
      ./functions/micromamba.zsh
    ])
  );
}
