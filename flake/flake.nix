{
  description = "NixOS config with SilentSDDM theme and Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Home Manager input
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # SilentSDDM theme input
    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, silentSDDM, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager

        ({ pkgs, ... }:
          let
            sddm-theme = silentSDDM.packages.${pkgs.system}.default.override {
              theme = "default"; # change to preferred preset
            };
          in {
            environment.systemPackages = [
              sddm-theme
              sddm-theme.test
            ];
            qt.enable = true;
            services.displayManager.sddm = {
              package = pkgs.kdePackages.sddm;
              enable = true;
              theme = sddm-theme.pname;
              extraPackages = sddm-theme.propagatedBuildInputs;
              settings.General = {
                GreeterEnvironment = "QML2_IMPORT_PATH=${sddm-theme}/share/sddm/themes/${sddm-theme.pname}/components/,QT_IM_MODULE=qtvirtualkeyboard";
                InputMethod = "qtvirtualkeyboard";
              };
            };
          })
      ];
    };
  };
}
