# ./modules/home-manager/applications/discord.nix
{ config, pkgs, ... }:

{
  home.packages = [
    pkgs.unstable.discord
  ];
}
