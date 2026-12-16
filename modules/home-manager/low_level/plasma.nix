{ config, pkgs, ... }:
{
  programs.plasma = {
    enable = true;

    workspace = {
      theme = "breeze-dark";
      colorScheme = "BreezeDark";
      lookAndFeel = "org.kde.breezedark.desktop";
      iconTheme = "Tela-dark";
      cursor.theme = "Vimix-cursors";
    };

    # KWallet: enabled, and never auto-close wallets on inactivity.
    # (pam_kwallet in configuration.nix unlocks it at login.)
    configFile."kwalletrc" = {
      Wallet = {
        Enabled = "true";
        "First Use" = "false";
        "Close on inactivity" = "false";
      };
    };

    # Custom keyboard shortcuts
    hotkeys.commands = {
      "toggle-hdr" = {
        name = "Toggle HDR";
        comment = "Toggle HDR and Wide Color Gamut on Innocn monitor";
        key = "Meta+H";
        command = "/home/km/nixos-config/scripts/toggle-hdr.sh";
      };
      # Swallow Meta+/ at the compositor level so apps (e.g. Electron) don't
      # type a literal "/" while whisper-dictation records. The daemon reads
      # raw evdev events, so it still sees the hotkey.
      "dictation-hotkey-swallow" = {
        name = "Dictation hotkey (swallow)";
        comment = "Consumes Meta+/ so apps don't type a slash; whisper-dictation reads the raw key";
        key = "Meta+/";
        command = "/run/current-system/sw/bin/true";
      };
    };
  };
}
