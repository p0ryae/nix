{
  description = "p0ryae's opinionated NixOS flake for server, development & gaming across systems";

  inputs = {
    self.submodules = true;

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/develop";

    nanocoder.url = "github:Nano-Collective/nanocoder";

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-gaming.url = "github:fufexan/nix-gaming";
    noctalia.url = "github:noctalia-dev/noctalia";
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mesa-git-nix = {
      url = "github:daaboulex/mesa-git-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cachyos.url = "github:xddxdd/nix-cachyos-kernel";
  };

  nixConfig = {
    extra-substituters = [
      "https://noctalia.cachix.org"
      "https://nixos-raspberrypi.cachix.org"
      "https://nix-community.cachix.org"
      "https://cache.lantian.pub/lantian"
    ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    ];
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      ...
    }:
    let
      mkHomeManager =
        { homeConfig }:
        {
          imports = [ inputs.home-manager.nixosModules.home-manager ];
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs self; };
            users.porya = import homeConfig;
          };
        };

      # builder for standard x86/amd64 machines
      mkHost =
        {
          hostname,
          homeConfig ? ./home/home.nix,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs self; };
          modules = [
            inputs.agenix.nixosModules.default
            inputs.disko.nixosModules.disko
            ./hosts/${hostname}/disko.nix
            ./hosts/${hostname}/configuration.nix
            inputs.lanzaboote.nixosModules.lanzaboote
            ./modules/base.nix
            ./modules/workstation.nix
            ./modules/secure-boot.nix
            inputs.nix-index-database.nixosModules.default
            inputs.cachyos.nixosModules.cachyos-eac
            inputs.cachyos.nixosModules.epic-eac
            (mkHomeManager { inherit homeConfig; })
            { networking.hostName = hostname; }
          ]
          ++ extraModules;
        };

      # builder for Raspberry Pi machines
      mkPiHost =
        {
          hostname,
          homeConfig ? ./home/home-hl.nix,
          piModules ? [ ],
        }:
        inputs.nixos-raspberrypi.lib.nixosSystem {
          specialArgs = { inherit inputs self; };
          modules = [
            inputs.agenix.nixosModules.default
            inputs.disko.nixosModules.disko
            ./hosts/${hostname}/disko.nix
            ./hosts/${hostname}/configtxt.nix
            ./modules/base.nix
            ./modules/pi.nix
            inputs.nix-index-database.nixosModules.default
            (mkHomeManager { inherit homeConfig; })
            { networking.hostName = hostname; }
          ]
          ++ piModules;
        };
    in
    {
      nixosConfigurations =
        builtins.listToAttrs (
          map
            (hostname: {
              name = hostname;
              value = mkHost { inherit hostname; };
            })
            [
              "fw13p"
              "b550f"
            ]
        )
        // {
          rpi5 = mkPiHost {
            hostname = "rpi5";
            piModules = [
              (
                { ... }:
                {
                  imports = with inputs.nixos-raspberrypi.nixosModules; [
                    raspberry-pi-5.base
                    # raspberry-pi-5.page-size-16k
                    raspberry-pi-5.display-vc4
                  ];
                }
              )
            ];
          };
        };
    };
}
