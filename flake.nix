{
  description = "Backstage developer portal for thecluster";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    systems.url = "github:UnstoppableMango/nix-systems";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix2container = {
      url = "github:nlewo/nix2container";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangonix = {
      url = "github:UnstoppableMango/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      imports = with inputs; [
        mangonix.flakeModules.ci
        systems.flakeModule or { }
        treefmt-nix.flakeModule
      ];

      perSystem =
        {
          inputs',
          lib,
          pkgs,
          self',
          ...
        }:
        {
          packages = {
            default = pkgs.callPackage ./nix/package.nix { };
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            image = inputs'.nix2container.packages.nix2container.buildImage rec {
              name = "ghcr.io/unmango/backstage";
              copyToRoot = pkgs.runCommand "tmp" { } "mkdir -p $out/tmp";
              perms = [
                {
                  path = copyToRoot;
                  regex = "/tmp";
                  mode = "1777";
                }
              ];
              config = {
                Entrypoint = [ (lib.getExe self'.packages.default) ];
                ExposedPorts."7007/tcp" = { };
                User = "65534:65534";
              };
            };
          };

          devShells.default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              gnumake
              nixfmt
              nodejs_24
              yarn-berry_4
              yarn-berry_4.yarn-berry-fetcher
            ];
          };

          treefmt.programs = {
            nixfmt.enable = true;
          };
        };
    };
}
