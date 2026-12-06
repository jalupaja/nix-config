let
  updateInterval = 32 * 24 * 60 * 60 * 1000; # Refresh about monthly.
  favicon = domain: "https://${domain}/favicon.ico";
in
{
  "Nix Packages" = {
    urls = [{
      template = "https://search.nixos.org/packages";
      params = [
      { name = "type"; value = "packages"; }
      { name = "query"; value = "{searchTerms}"; }
      ];
    }];
    icon = favicon("search.nixos.org");
    inherit updateInterval;
    definedAliases = [ "<np" ];
  };

  "Nix Options" = {
    urls = [{
      template = "https://search.nixos.org/options";
      params = [
      { name = "type"; value = "packages"; }
      { name = "query"; value = "{searchTerms}"; }
      ];
    }];
    icon = favicon("search.nixos.org");
    inherit updateInterval;
    definedAliases = [ "<no" ];
  };

  "Nix noogle" = {
    urls = [{
      template = "https://noogle.dev/";
      params = [
      { name = "term"; value = "{searchTerms}"; }
      ];
    }];
    icon = favicon("noogle.dev");
    inherit updateInterval;
    definedAliases = [ "<nop" ];
  };

  "Nix Hound" = {
    urls = [{
      template = "https://search.nix.gsc.io/";
      params = [
      { name = "q"; value = "{searchTerms}"; }
      ];
    }];
    icon = favicon("search.nix.gsc.io");
    inherit updateInterval;
    definedAliases = [ "<nh" ];
  };
  "NixOS Wiki" = {
    urls = [{ template = "https://nixos.wiki/index.php?search={searchTerms}"; }];
    icon = favicon("nixos.wiki");
    inherit updateInterval;
    definedAliases = [ "<nw" ];
  };

  "Home Manager Option Search" = {
    urls = [{ template = "https://home-manager-options.extranix.com/?query={searchTerms}&release=master"; }];
    icon = favicon("nixos.wiki");
    inherit updateInterval;
    definedAliases = [ "<ho" ];
  };

  "Rust Std" = {
    urls = [{ template = "https://doc.rust-lang.org/std/?search={searchTerms}"; }];
    icon = favicon("rust-lang.org");
    inherit updateInterval;
    definedAliases = [ "<rsd" ];
  };

  "Crates.io" = {
    urls = [{ template = "https://crates.io/search?q={searchTerms}"; }];
    icon = favicon("crates.io");
    inherit updateInterval;
    definedAliases = [ "<cr" ];
  };

  "Pip / PyPi" = {
    urls = [{ template = "https://pypi.org/search/?q={searchTerms}"; }];
    icon = favicon("python.org");
    inherit updateInterval;
    definedAliases = [ "<pip" "<py" ];
  };

  "wiki DE" = {
    urls = [{
      template = "https://de.wikipedia.org/wiki/{searchTerms}";
    }];
    icon = favicon("wikipedia.org");
    inherit updateInterval;
    definedAliases = [ "<wd" ];
  };

  "wiki EN" = {
    urls = [{
      template = "https://en.wikipedia.org/wiki/{searchTerms}";
    }];
    icon = favicon("wikipedia.org");
    inherit updateInterval;
    definedAliases = [ "<we" ];
  };

  "Startpage" = {
    urls =  [{
      template = "https://www.startpage.com/sp/search";
      params = [
      {name = "query"; value = "{searchTerms}";}
      {name = "cat"; value = "web";}
      ];
    }];
    definedAliases = [ "<sp" ];
    icon = favicon("startpage.com");
    inherit updateInterval;
  };

  "alternativeto.net" = {
    urls = [{template = "https://alternativeto.net/browse/search/?q={searchTerms}";}];
    icon = favicon("alternativeto.net");
    inherit updateInterval;
    definedAliases = [ "<alto" ];
  };

  "ddg" = {
    urls = [{template = "https://duckduckgo.com/?t=h_&q={searchTerms}&ia=web";}];
    icon = favicon("duckduckgo.com");
    inherit updateInterval;
    definedAliases = [ "<ddg" ];
  };

  "ecosia" = {
    urls = [{template = "https://www.ecosia.org/search?method=index&q={searchTerms}";}];
    icon = favicon("ecosia.org");
    inherit updateInterval;
    definedAliases = [ "<e" ];
  };

  "brave" = {
    urls = [{template = "https://search.brave.com/search?q={searchTerms}&source=web";}];
    icon = favicon("brave.com");
    inherit updateInterval;
    definedAliases = [ "<b" ];
  };
}
