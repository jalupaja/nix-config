{ addons, search }:
{
  id = 2;
  isDefault = true;
  extensions.packages = with addons; [
    vim-vixen
    ublock-origin
    bitwarden
    darkreader
    cookie-autodelete
  ];
  search = {
    force = true;
    default = "ddg";
    engines = {
      "brave" = search.brave;
      "ddg" = search.ddg;
      "Startpage" = search.Startpage;
    };
  };

  settings = {
    "privacy.sanitize.sanitizeOnShutdown" = false;
  };
}
