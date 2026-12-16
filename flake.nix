{
  description = "My Basic NixOS Config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur.url = "github:nix-community/NUR";

    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    whisper-dictation = {
      url = "github:jacopone/whisper-dictation";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "https://flakehub.com/f/gmodena/nix-flatpak/0.8.0.tar.gz";

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, nur, antigravity-nix, plasma-manager, whisper-dictation, nix-flatpak, ... }: {
    nixosConfigurations.my-basic-nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ({ nixpkgs.overlays = [
          nur.overlays.default
          antigravity-nix.overlays.default
          # Expose nixpkgs-unstable as `pkgs.unstable` for packages that need
          # to track unstable (e.g. vesktop).
          (final: prev: {
            unstable = import nixpkgs-unstable {
              system = prev.system;
              config = prev.config;
            };
          })
          (final: prev: {
            antigravity = final.google-antigravity;
          })
          (final: prev: {
            # Upstream wrapper only puts gtk4 + gobject-introspection in
            # GI_TYPELIB_PATH, but importing Gtk-4.0 also needs graphene,
            # pango, harfbuzz, glib and gdk-pixbuf typelibs (the daemon
            # crashed with "Typelib file for namespace 'Graphene' not found").
            whisper-dictation = (whisper-dictation.packages.${prev.system}.default).overrideAttrs (old: {
              postFixup = (old.postFixup or "") + ''
                wrapProgram $out/bin/whisper-dictation \
                  --prefix GI_TYPELIB_PATH : ${
                    final.lib.makeSearchPath "lib/girepository-1.0" [
                      final.gtk4
                      final.graphene
                      # pango/glib are multi-output; default output is -bin
                      # and has no typelibs, so point at .out explicitly.
                      final.pango.out
                      final.harfbuzz
                      final.glib.out
                      final.gdk-pixbuf
                      final.gobject-introspection
                    ]
                  }
              '';
            });
          })
        ]; })
        { nixpkgs.config.allowUnfree = true; }
        
        ./configuration.nix
        ./modules/config/mullvad.nix
        ./modules/config/plex.nix
        ./modules/config/flatpak.nix

        nix-flatpak.nixosModules.nix-flatpak

        home-manager.nixosModules.home-manager {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "bak";
          home-manager.users.km = import ./home.nix;
          home-manager.sharedModules = [
            plasma-manager.homeModules.plasma-manager
          ];
        }
      ];
    };
  };
}