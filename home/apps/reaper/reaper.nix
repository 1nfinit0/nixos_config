{ pkgs, ... }:

let
  reaper = pkgs.symlinkJoin {
    name = "reaper-pipewire";
    paths = [ pkgs.reaper ];

    nativeBuildInputs = [ pkgs.makeWrapper ];

    postBuild = ''
      rm $out/bin/reaper

      makeWrapper ${pkgs.reaper}/bin/reaper $out/bin/reaper \
        --prefix LD_LIBRARY_PATH : "${pkgs.pipewire.jack}/lib"
    '';
  };
in
{
  home.packages = [
    reaper
    pkgs.qpwgraph
  ];
}
