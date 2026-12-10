# DESKTOP ENV PROGRAMS
{ pkgs, scripts, ... }:
{
  systemd.user.services = {
    awww-daemon = {
      Unit = {
        Description = "awww wallpaper daemon";
        PartOf = [ "hyprland-session.target" ];
      };
      Service.ExecStart = "${pkgs.awww}/bin/awww-daemon";
    };

    wallpaper = {
      Unit = {
        Description = "Apply saved wallpaper settings";
        PartOf = [ "hyprland-session.target" ];
        Requires = [ "awww-daemon.service" ];
        After = [ "awww-daemon.service" ];
      };
      Service = {
        Type = "exec";
        ExecStart = "${scripts.wallpaper} --apply";
        RemainAfterExit = true;
      };
      Install.WantedBy = [ "hyprland-session.target" ];
    };
  };

  home.packages = with pkgs; [
    grim
    grimblast
    slurp
    awww
    wlr-randr
    wdisplays # gui display positioning
    swaylock-effects
    #swaynotificationcenter
    ripdrag
    webcamoid # camera
  ];
  imports = [
		# Desktop environment
    ./programs/hyprland.nix
    # ./programs/xdg-portal.nix # enable screen share
    ./programs/waybar.nix
		# clipboard manager
    ./programs/cliphist.nix
    #./programs/clipman.nix
		# notification manager
    ./programs/dunst.nix
    #./programs/mako.nix
		# dmenu replacements
    ./programs/rofi.nix
    #./programs/fuzzel.nix
  ];
}
