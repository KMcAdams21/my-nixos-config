{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    # stable nixpkgs ships GIMP 3.0.x; gimp-mcp requires GIMP 3.2+
    unstable.gimp
  ];
}
