# ./modules/home-manager/applications/firefox.nix
{ config, pkgs, ... }:

let
  # Firefox Developer Edition can't use the Home Manager-generated profiles.ini
  # (a read-only symlink into the Nix store), so without an explicit profile it
  # creates a fresh random dev-edition-default profile on every launch.
  # Give it its own writable profile directory instead.
  firefox-devedition = pkgs.writeShellScriptBin "firefox-devedition" ''
    mkdir -p "$HOME/.mozilla/firefox-dev-edition"
    exec ${pkgs.firefox-devedition}/bin/firefox-devedition \
      --profile "$HOME/.mozilla/firefox-dev-edition" \
      --name firefox-devedition "$@"
  '';
in
{
  programs.firefox = {
    enable = true;
    configPath = ".mozilla/firefox";
    profiles.default = {
      settings = {
        "browser.startup.page" = 3;
        "browser.startup.homepage" = "https://nixos.org";

        # Enable native vertical tabs.
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
      };

      extensions = {
        packages = with pkgs.nur.repos.rycee.firefox-addons; [
          violentmonkey
          onepassword-password-manager
          tabwrangler
        ];
      };
    };
  };

  # Developer Edition (Beta channel) alongside stable Firefox.
  home.packages = [ firefox-devedition ];

  xdg.desktopEntries.firefox-devedition = {
    name = "Firefox Developer Edition";
    genericName = "Web Browser";
    comment = "Firefox Developer Edition (Beta channel)";
    exec = "firefox-devedition %U";
    icon = "${pkgs.firefox-devedition}/share/icons/hicolor/128x128/apps/firefox-devedition.png";
    terminal = false;
    categories = [
      "Network"
      "WebBrowser"
    ];
    startupNotify = true;
    settings = {
      StartupWMClass = "firefox-devedition";
    };
    actions = {
      new-private-window = {
        name = "New Private Window";
        exec = "firefox-devedition --private-window %U";
      };
      new-window = {
        name = "New Window";
        exec = "firefox-devedition --new-window %U";
      };
    };
  };
}
