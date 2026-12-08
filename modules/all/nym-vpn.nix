{ config, inputs, lib, pkgs, ... }:
let
  # Upstream's GUI module imports the core package, and its GUI package has a
  # misspelled option name. Supply the expected alias until upstream fixes it.
  gui = import (inputs.nym-vpn.outPath + "/_nixos/packages/gui.nix") {
    inherit lib pkgs;
    config = config // {
      services = config.services // { ny-vpn.gui = config.services.nym-vpn.gui; };
    };
  };
in
{
  # Import upstream components individually: its SOPS component declares a
  # secret even when optional account-secret management is disabled.
  imports = map (name:
    (import (inputs.nym-vpn.outPath + "/modules/nym/${name}.nix") {
      inherit lib;
      config = { };
    }).flake.nixosModules.default
  ) [ "options" "daemon" "firewall" "polkit" ];

  # The upstream DNS component currently has an invalid string expression.
  services.resolved.enable = true;

  home-manager.users.jalupa.home.packages = [ gui.nym-vpn-app gui.nym-vpn-desktop ];
  services.nym-vpn = {
    enable = true;
    users = [ "jalupa" ];
    gui.enable = true;
    # Upstream's default hash is incorrect for its current GUI release.
    gui.sha256 = lib.mkIf (config.services.nym-vpn.gui.version == "2026.16.0")
      "sha256-D6SxSXfOXn7eOJ4X6HOdtmqyW0YJF8xdAROEYW1mjj4=";
    lan = {
      enable = true;
      nameservers = [ ];
    };
  };

  # Upstream only applies this setting in its auto-connect service.
  systemd.services.nym-vpn-allow-lan = {
    wantedBy = [ "nym-vpnd.service" ];
    after = [ "nym-vpnd.service" ];
    serviceConfig = {
      Type = "oneshot";
      Restart = "on-failure";
      RestartSec = 2;
      ExecStart = "/run/current-system/sw/bin/nym-vpnc lan set allow";
    };
  };
}
