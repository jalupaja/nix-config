{ pkgs, unfreePkgs, ... }:
{
  home.packages = with pkgs; [
    # TMP
		ffmpeg

		# Uni TMP
		unfreePkgs.chatgpt
    eduvpn-client
    # zotero
    threema-desktop
    codex
  ];

  imports = [
  ];
}

