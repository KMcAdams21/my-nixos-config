{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    unstable.anki-bin
    mpv
  ];
}
