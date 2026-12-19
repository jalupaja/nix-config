{ addons, search }:
{
  isDefault = false;
  id = 0;
  path = "research";
  extensions.packages = with addons; [
    vim-vixen
    ublock-origin
    darkreader
  ];
  search = {
    force = true;
    default = "bravesearch";
    engines = {
      "bravesearch" = search.brave;
      "ddg" = search.ddg;
      "Startpage" = search.Startpage;
      "ecosia" = search.ecosia;

      "Wikipedia" = search."wiki EN";
      "alternativeto" = search."alternativeto.net";

      "Nix Packages" = search."Nix Packages";
      "Nix Options" = search."Nix Options";
      "Nix noogle" = search."Nix noogle";
      "Nix Hound" = search."Nix Hound";
      "NixOS Wiki" = search."NixOS Wiki";
      "Home Manager Option Search" = search."Home Manager Option Search";
    };
  };
}
