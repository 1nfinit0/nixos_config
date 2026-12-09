{ config, pkgs, ... }:
{
	imports = [
		./development/git/git.nix
		./development/python/python.nix
		./development/java/java.nix
		./development/netbeans/netbeans.nix
		./development/pgadmin/pgadmin.nix
		./development/node/node.nix
    ./development/copilot/copilot.nix
    #./development/claude/claude-code.nix
    ./development/opencode/opencode.nix

		./apps/browser/browser.nix
		./apps/rofi/rofi.nix
		./apps/kitty/kitty.nix
		./apps/vscode/vscode.nix
		./apps/neovim/neovim.nix
		./apps/latex/latex.nix
		./apps/wine/wine.nix
		./apps/qgis/qgis.nix
    ./apps/cisco/cisco.nix
    ./apps/reaper/reaper.nix
    ./apps/discord/discord.nix

		./desktop/hyprland.nix

		./shell
		./fonts/fonts.nix

		./packages.nix
  ];

	home.sessionVariables = {
	  CLIPHIST_MAX_ITEMS = "50";
  	};

  home.stateVersion = "25.11";
}
