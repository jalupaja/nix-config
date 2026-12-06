{ addons, ... }:
let
  sharedSettings = import ./settings.nix;
  search = import ./search-engines.nix;

  loadProfile = name: profileFile:
    let
      profile = import profileFile { inherit addons search; };
    in
    profile // {
      inherit name;
      settings = sharedSettings // (profile.settings or {});

      # Home Manager imports nonempty lists and replaces the profile's bookmarks.
      bookmarks = {
        force = true;
        settings = import (./bookmarks + "/${name}.nix");
      };
    };
in
{
  programs.firefox = {
    enable = true;
    profiles = builtins.mapAttrs loadProfile {
      research = ./profiles/research.nix;
      shopping = ./profiles/shopping.nix;
      uni = ./profiles/uni.nix;
      github = ./profiles/github.nix;
      discord = ./profiles/discord.nix;
    };
  };
}
