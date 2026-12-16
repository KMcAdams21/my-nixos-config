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
  ];

  # uv must not download generic-CPython builds on NixOS; use the nix python
  home.sessionVariables = {
    UV_PYTHON_DOWNLOADS = "never";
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
    ./modules/home-manager/applications/obs.nix
    ./modules/home-manager/applications/owocr.nix
    ./modules/home-manager/applications/anki.nix
    ./modules/home-manager/applications/godot.nix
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
