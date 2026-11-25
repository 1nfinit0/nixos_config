{
  programs.zsh.shellAliases = {
    l = "eza -lh --icons --sort=modified --no-permissions --no-user --no-filesize";
    ll = "eza -lh --icons --sort=modified";
    la = "eza -lah --icons --sort=modified";
    lt = "eza --tree";
    cat = "bat --plain";
    grep = "rg";
    icat = "kitty +kitten icat";
    rebuild = "sudo nixos-rebuild switch --flake .";
    build = "sudo nixos-rebuild build --flake .";
    update = "nix flake update && sudo nixos-rebuild switch --flake .";
    check = "nix flake check";
  };
}
