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
}
