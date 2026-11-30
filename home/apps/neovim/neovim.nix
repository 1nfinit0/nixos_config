{ config, pkgs, ... }:
{
  imports = [
    ./modules/options.nix
    ./modules/keymaps.nix
    ./modules/clipboard.nix
    ./modules/autosave.nix
    ./modules/terminal.nix
    ./modules/completion.nix
    ./modules/lsp.nix
    ./modules/ui.nix
  ];

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;
  };
}
