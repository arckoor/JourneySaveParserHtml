{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
  };

  outputs = {
    nixpkgs,
    flake-utils,
    ...
  } @ inputs:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {
          inherit system;
        };

        node = pkgs.nodejs;
        pnpm = pkgs.pnpm;

        journey-save-parser = pkgs.stdenv.mkDerivation rec {
          pname = "journey-save-parser";
          version = "latest";
          src = pkgs.lib.fileset.toSource rec {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              (root + /nuxt.config.ts)
              (root + /env.d.ts)
              (root + /package.json)
              (root + /pnpm-lock.yaml)
              (root + /tsconfig.json)
              (root + /app)
              (root + /public)
            ];
          };

          nativeBuildInputs = [
            node
            pkgs.pnpmConfigHook
            pnpm
          ];

          pnpmDeps = pkgs.fetchPnpmDeps {
            inherit pname version src;
            fetcherVersion = 5;
            hash = "sha256-8RYl5pgjke8bp4nXx0BPBJ2Ly0PYzb32ZrCoroNcoUI=";
          };

          buildPhase = ''
            pnpm generate
          '';
          installPhase = ''
            mkdir -p $out
            cp -r .output/public/* $out
          '';
        };
      in {
        devShells.default = pkgs.mkShell {
          packages = [
            node
            pnpm
          ];
        };

        packages.default = journey-save-parser;
      }
    );
}
