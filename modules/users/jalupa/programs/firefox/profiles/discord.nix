{ addons, search }:
{
  id = 4;
  extensions.packages = with addons; [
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
    "browser.startup.homepage" = "https://discord.com/app";
  };
}
