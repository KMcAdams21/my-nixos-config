# ./modules/home-manager/applications/vesktop.nix
{ config, pkgs, ... }:

{
  programs.vesktop = {
    enable = true;
    package = pkgs.unstable.vesktop;

    settings = {
      tray = true;
      minimizeToTray = true;
      disableSmoothScroll = true;
      hardwareAcceleration = true;
    };
  };
}
