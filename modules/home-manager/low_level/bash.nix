{ config, pkgs, ... }:

{
  programs.bash.enable = true;

  home.shellAliases = {
    dev = "nix-shell ~/nixos-config/dev.nix";
  };

  programs.bash.initExtra = ''
    nix() {
      if [ "$1" = "dev" ]; then
        shift
        nix-shell "$HOME/nixos-config/dev.nix" "$@"
      else
        command nix "$@"
      fi
    }
  '';
}
