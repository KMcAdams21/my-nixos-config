# Declarative Flatpak management via the nix-flatpak module.
# Flatpaks are stored outside the Nix store (/var/lib/flatpak); this just
# declares which remote + apps should exist and lets nix-flatpak reconcile them.
{

  services.flatpak = {
    enable = true;

    # Flathub is nix-flatpak's default, declared explicitly for clarity.
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];

    packages = [
      # Dynamic/WE-style wallpapers. The Flatpak bundles the KDE Plasma
      # wallpaper plugin (activate it from the app's settings after install).
      "org.waywallen.waywallen"
    ];

    # Keep repeated `nixos-rebuild switch` idempotent (no forced updates).
    # Flip to true (or enable update.auto) if you want automatic updates.
    update.onActivation = false;
  };

  # NixOS does not add the Flatpak export dirs to XDG_DATA_DIRS, so Flatpak
  # apps (e.g. Waywallen) never show up in the KDE app launcher. Append them
  # for the graphical session.
  environment.extraInit = ''
    export XDG_DATA_DIRS="$XDG_DATA_DIRS:/var/lib/flatpak/exports/share:''${XDG_DATA_HOME:-$HOME/.local/share}/flatpak/exports/share"
  '';
}
