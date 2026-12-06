{ addons, search }:
{
  id = 1;
  extensions.packages = with addons; [
    vim-vixen
    ublock-origin
    darkreader
    bitwarden
    multi-account-containers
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
  # containers = {
  #   "research" = {
  #     name = "research";
  #     id = 0;
  #     color = "green";
  #     icon = "chill";
  #   };
  #   "shopping" = {
  #     name = "shopping";
  #     id = 1;
  #     color = "red";
  #     icon = "cart";
  #   };
  # };

  settings = {
    "privacy.sanitize.sanitizeOnShutdown" = false;
  };
}
