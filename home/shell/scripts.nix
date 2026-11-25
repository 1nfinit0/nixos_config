{ pkgs, lib, ... }:
let
  jrun = pkgs.writeShellScriptBin "jrun" (builtins.readFile ./scripts/jrun.sh);

  icatPaste = pkgs.writeShellScriptBin "icat-paste" ''
    export PATH=${lib.makeBinPath [
      pkgs.wl-clipboard
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.kitty
    ]}:$PATH
    ${builtins.readFile ./scripts/icat-paste.sh}
  '';
in
{
  home.packages = [ jrun icatPaste ];
}
