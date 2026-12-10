{ pkgs, lib, ... }:
{
startup = lib.filter (a: a!= "") (lib.splitString "\n"
''
		${pkgs.networkmanagerapplet}/bin/nm-applet --indicator

    #${pkgs.syncthing}/bin/syncthing
''
);
}
