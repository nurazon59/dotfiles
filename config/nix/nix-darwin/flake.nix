{
  description = "nix-darwin dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    mise.url = "github:jdx/mise";
    mise.inputs.nixpkgs.follows = "nixpkgs";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nurazon59-packages = {
      url = "github:nurazon59/nix-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-claude-code.url = "github:ryoppippi/nix-claude-code";
    codex-cli-nix.url = "github:sadjow/codex-cli-nix";
    pi = {
      url = "github:lukasl-dev/pi.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-your-shell = {
      url = "github:MercuryTechnologies/nix-your-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    arto = {
      url = "github:arto-app/Arto";
    };
    agent-skills.url = "github:Kyure-A/agent-skills-nix";
    hermes-agent.url = "github:NousResearch/hermes-agent";
    safe-chain-nix.url = "github:jeremywgleeson/safe-chain-nix";
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    skills = {
      url = "github:nurazon59/skills";
      flake = false;
    };
    caveman-skills = {
      url = "github:JuliusBrussee/caveman";
      flake = false;
    };
    natural-japanese-skills = {
      url = "github:coji/natural-japanese";
      flake = false;
    };
    yomiyasu-skills = {
      url = "github:nanaism/yomiyasu";
      flake = false;
    };
    imozuru-skills = {
      url = "github:MaryCache/imozuru/d33a9d8b261293b6051ec74f135f6b726d58b1be";
      flake = false;
    };
    pull-request-review-context = {
      url = "github:nurazon59/pull-request-review-context";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      nix-index-database,
      home-manager,
      neovim-nightly-overlay,
      mise,
      pi,
      firefox-addons,
      nix-your-shell,
      arto,
      ...
    }:
    let
      darwinPkgs = import inputs.nixpkgs {
        system = "aarch64-darwin";
      };
      mkSystem =
        user:
        nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit
              user
              neovim-nightly-overlay
              arto
              pi
              mise
              ;
          };
          modules = [
            (
              { config, pkgs, ... }:
              {
                imports = [
                  ./system.nix
                  ./packages.nix
                  ./homebrew.nix
                ];

                nix.settings.experimental-features = "nix-command flakes";
                nix.settings.auto-optimise-store = true;
                nix.settings.extra-substituters = [
                  "https://mise-nix-cache.itk-koshiishi.net"
                ];
                nix.settings.extra-trusted-public-keys = [
                  "mise-cache-1:oo46HcMAlPLK9Ew0aOzcpeuLOJot4K+Ko7wr13KqiFs="
                ];
                nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
                programs.fish.enable = true;
                environment.interactiveShellInit = ''
                  . "${
                    config."home-manager".users.${user}.home.sessionVariablesPackage
                  }/etc/profile.d/hm-session-vars.sh"
                '';
                system.primaryUser = user;

                security.pam.services.sudo_local = {
                  touchIdAuth = true;
                  reattach = true;
                };

                nix.gc = {
                  automatic = true;
                  interval = {
                    Hour = 3;
                    Minute = 15;
                  };
                  options = "--delete-older-than 30d";
                };

                users.users.${user} = {
                  home = "/Users/${user}";
                  shell = pkgs.fish;
                };

                nixpkgs.overlays = [
                  (_final: prev: {
                    direnv = prev.direnv.overrideAttrs (_: {
                      doCheck = false;
                    });
                  })
                  firefox-addons.overlays.default
                  nix-your-shell.overlays.default
                  inputs.nurazon59-packages.overlays.default
                ];
                nixpkgs.config.allowUnfree = true;

                system.configurationRevision = self.rev or self.dirtyRev or null;
                system.stateVersion = 6;
                nixpkgs.hostPlatform = "aarch64-darwin";
              }
            )
            nix-index-database.darwinModules.nix-index
            { programs.nix-index-database.comma.enable = true; }
            home-manager.darwinModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "bak";
              home-manager.extraSpecialArgs = { inherit user inputs; };
              home-manager.users.${user} = import ../home-manager/home.nix;
            }
          ];
        };
    in
    {
      packages.aarch64-darwin.nvim-config = import ../neovim/config.nix {
        pkgs = darwinPkgs;
      };
      packages.aarch64-darwin.vulnix = darwinPkgs.vulnix;

      darwinConfigurations = {
        work = mkSystem "koshiishi";
        personal = mkSystem "itsuki54";
      };
    };
}
