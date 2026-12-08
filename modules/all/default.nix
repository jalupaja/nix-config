# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, inputs, ... }:

let
  hyprlandPackages = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports =
    [
      # TODO most should probably go to user
			# include default packages
			./pkgs.nix
      ./docker.nix
			# ./nix-ld.nix
      ./nginx.nix
      ./tailscale.nix
      ./openvpn.nix
      ./nym-vpn.nix
      ./kvm.nix
		];

  nix = {
      # package = pkgs.nixFlakes;
			# package = nixVersions.stable;
    settings = {
      substituters =
        ["https://cache.nixos.org" "https://nix-community.cachix.org" "https://hyprland.cachix.org" "https://ros.cachix.org"];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="
      ];
      experimental-features = [ "nix-command" "flakes" ];
    };
  };

 # TODO remove
    nixpkgs.config.permittedInsecurePackages = [
      "libsoup-2.74.3"
      "firefox-esr-140-bin-unwrapped-140.17.0esr" # Temporary Zotero dependency.
    ];

	# Kernel
	boot.kernelPackages = pkgs.linuxPackages_latest;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

	# clean /tmp on Boot
	boot.tmp.cleanOnBoot = true;

  networking.hostName = "debian"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

# Configure network proxy if necessary
# networking.proxy.default = "http://user:password@proxy:port/";
# networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

# Enable networking
networking.networkmanager.enable = true;

# Set your time zone.
time.timeZone = "Europe/Berlin";

# Select internationalisation properties.
i18n.defaultLocale = "en_US.UTF-8";

i18n.extraLocaleSettings = {
  LC_ADDRESS = "de_DE.UTF-8";
  LC_IDENTIFICATION = "de_DE.UTF-8";
  LC_MEASUREMENT = "de_DE.UTF-8";
  LC_MONETARY = "de_DE.UTF-8";
  LC_NAME = "de_DE.UTF-8";
  LC_NUMERIC = "de_DE.UTF-8";
  LC_PAPER = "de_DE.UTF-8";
  LC_TELEPHONE = "de_DE.UTF-8";
  LC_TIME = "de_DE.UTF-8";
};

# Enable the X11 windowing system.
#	services.xserver.enable = true;

# Enable the KDE Plasma Desktop Environment.
#	services.xserver.desktopManager.plasma5.enable = true;

# Configure keymap in X11
#	services.xserver = {
#		layout = "eu";
#		xkbVariant = "";
#		xkbOptions = "caps:escape_shifted_capslock";
#	};

console.useXkbConfig = true;

services.fwupd.enable = true;

# Enable CUPS to print documents.
services.printing.enable = true;

# Enable vpn client
# services.mullvad-vpn.enable = true;

# Enable sound with pipewire.
services.pulseaudio.enable = false;
security.rtkit.enable = true;
# TODO
security.pam.services.swaylock = {};
security.pam.services.kwallet = {
  name = "kwallet";
  enableKwallet = true;
};

services.displayManager.lemurs.enable = true;
# TODO
# Lemurs 0.4.0 sets the seat after opening PAM; pam_systemd needs it earlier.
# Remove this workaround when the packaged release includes the upstream fix.
services.displayManager.lemurs.package = pkgs.lemurs.overrideAttrs (old: {
  postPatch = (old.postPatch or "") + ''
    substituteInPlace src/main.rs \
      --replace-fail '    let tty = config.tty;' "" \
      --replace-fail '    set_seat_vars(&mut process_env, tty);' "" \
      --replace-fail '    let auth_session = try_auth(username, password, &config.pam_service)?;' '    let tty = config.tty; set_seat_vars(&mut process_env, tty); let auth_session = try_auth(username, password, &config.pam_service)?;'
  '';
});

services.pipewire = {
  enable = true;
  alsa.enable = true;
  alsa.support32Bit = true;
  pulse.enable = true;
# If you want to use JACK applications, uncomment this
#jack.enable = true;

# use the example session manager (no others are packaged yet so this is enabled by default,
# no need to redefine it in your config for now)
#media-session.enable = true;
    };

# Enable touchpad support (enabled default in most desktopManager).
# services.xserver.libinput.enable = true;

# Define a user account. Don't forget to set a password with ‘passwd’.
users.users.jalupa = {
  isNormalUser = true;
  description = "jalupa";
  extraGroups = [ "jalupa" "networkmanager" "wheel" "video" "audio" "dialout" "adbusers" "libvirtd" "seat" ];
};

services.udev.packages = [ pkgs.vial ];
services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", KERNEL=="intel_backlight", MODE="0666", RUN+="${pkgs.coreutils}/bin/chmod a+w /sys/class/backlight/%k/brightness"
  '';

# TODO move into home-manager (didn't work for me)
# Use the same Hyprland build for the login session and Home Manager plugins.
programs.hyprland = {
  enable = true;
  package = hyprlandPackages.hyprland;
  portalPackage = hyprlandPackages.xdg-desktop-portal-hyprland;
};
programs.dconf.enable = true;
# programs.adb.enable = true;

# Allow unfree packages
nixpkgs.config.allowUnfree = true;

# Some programs need SUID wrappers, can be configured further or are
# started in user sessions.
# programs.mtr.enable = true;
# programs.gnupg.agent = {
#   enable = true;
#   enableSSHSupport = true;
# };

# List services that you want to enable:
services.udisks2.enable = true; # automount service
security.polkit.extraConfig = ''
  polkit.addRule(function(action, subject) {
    if (subject.user === "jalupa" && subject.local &&
        action.lookup("drive.removable.bus") === "usb" &&
        (action.id === "org.freedesktop.udisks2.filesystem-mount" ||
         action.id === "org.freedesktop.udisks2.filesystem-mount-system" ||
         action.id === "org.freedesktop.udisks2.filesystem-mount-other-seat")) {
      return polkit.Result.YES;
    }
  });
'';
# Enable the OpenSSH daemon.
# services.openssh.enable = true;

# Open ports in the firewall.
# networking.firewall.allowedTCPPorts = [ ... ];
# networking.firewall.allowedUDPPorts = [ ... ];
# Or disable the firewall altogether.
# networking.firewall.enable = false;

# This value determines the NixOS release from which the default
# settings for stateful data, like file locations and database versions
# on your system were taken. It‘s perfectly fine and recommended to leave
# this value at the release version of the first install of this system.
# Before changing this value read the documentation for this option
# (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
system.stateVersion = "26.11"; # Did you read the comment?

swapDevices = [{
  device = "/var/lib/swapfile";
  size = 16*1024; # 16 GiB
}];

nix.gc = {
  automatic = true;
  persistent = true;
  dates = "20:00";
  options = "--delete-older-than 14d";
};
}
