{ config, pkgs, ... }:

{
  home.username = "km";
  home.homeDirectory = "/home/km";
  home.stateVersion = "26.05"; # Make sure this matches your NixOS version

  home.packages = with pkgs; [
    spotify
    lyrebird
    pkgs.qbittorrent
    dnsutils  # provides dig and nslookup
    unstable.uv
    python3
    # ha-mcp requires Python 3.14; expose only `python3.14` so it does not
    # collide with the profile's python3 (3.13).
    (writeShellScriptBin "python3.14" ''
      exec ${unstable.python314}/bin/python3.14 "$@"
    '')
  ];

  # uv must not download generic-CPython builds on NixOS; use the nix python
  home.sessionVariables = {
    UV_PYTHON_DOWNLOADS = "never";

    # Global Proton HDR on KDE Plasma Wayland. These live in the Steam
    # process environment, so every game Steam launches inherits them and
    # no per-game launch options are needed. Requires GE-Proton (the only
    # installed tool with Wine's Wayland driver) as Steam's global Proton,
    # HDR enabled on the monitor (Meta+H), and HDR switched on in-game.
    PROTON_ENABLE_WAYLAND = "1";
    PROTON_ENABLE_HDR = "1";
    DXVK_HDR = "1";
    ENABLE_HDR_WSI = "1";
  };

  # Import individual Home Manager modules for specific applications/services
  imports = [
    # Applications
    ./modules/home-manager/applications/git.nix
    ./modules/home-manager/applications/vscode.nix
    ./modules/home-manager/applications/firefox.nix
    ./modules/home-manager/applications/dolphin.nix
    ./modules/home-manager/applications/googleChrome.nix
    ./modules/home-manager/applications/antigravity.nix
    ./modules/home-manager/applications/onepassword.nix
    ./modules/home-manager/applications/prusaslicer.nix
    ./modules/home-manager/applications/obsidian.nix
    ./modules/home-manager/applications/blender.nix
    ./modules/home-manager/applications/youtube-music.nix
    ./modules/home-manager/applications/r2modman.nix
    ./modules/home-manager/applications/prismlauncher.nix
    ./modules/home-manager/applications/melonDS.nix
    ./modules/home-manager/applications/retroarch.nix
    ./modules/home-manager/applications/vesktop.nix
    ./modules/home-manager/applications/discord.nix
    ./modules/home-manager/applications/obs.nix
    ./modules/home-manager/applications/owocr.nix
    ./modules/home-manager/applications/anki.nix
    ./modules/home-manager/applications/godot.nix
    ./modules/home-manager/applications/gimp.nix
    ./modules/home-manager/applications/game-bots.nix
    ./modules/home-manager/applications/whisper.nix

    # Shell Configuration
    ./modules/home-manager/low_level/bash.nix
    ./modules/home-manager/low_level/readline.nix

    # Services
    ./modules/home-manager/low_level/ssh.nix

    # Theme Configuration
    ./modules/home-manager/low_level/plasma.nix
    ./modules/home-manager/low_level/theme.nix
    ./modules/home-manager/low_level/waywallen.nix
    
    # Custom Modules
    ./modules/home-manager/audio-switch.nix
    ./modules/home-manager/noisetorch.nix
  ];
}
