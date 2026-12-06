{ addons, search }:
{
  id = 3;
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
    };
  };

  settings = {
    "browser.startup.page" = 1;
    "browser.startup.homepage" = "https://github.com";
  };
}
