# Nix flake for prebuilt native VelaRun binaries.
#
# Host this file at the root of the public repo github.com/sternnebel/velarun-releases
# (next to the release assets). End users can then run:
#   nix run github:sternnebel/velarun-releases -- --version
#   nix profile install github:sternnebel/velarun-releases
#
# No source code or Python installation is required: the flake wraps the same
# release tarballs that Homebrew and install.sh use. Update `version` and the
# three `hash` values (SRI of SHA256SUMS.txt) on every release.
{
  description = "VelaRun: local-first flight deck for reviewed, CI-green pull requests (Claude & Codex)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      version = "0.2.12";
      assets = {
        "aarch64-darwin" = {
          name = "darwin-arm64";
          hash = "sha256-Z2Wd4eV3bBvovxHdUVBfg9Rm4QqNL9qfpVHpbzWEoEg=";
        };
        "aarch64-linux" = {
          name = "linux-aarch64";
          hash = "sha256-BfyFAOQHpdjfYe4C0R1a7Lb5P2qE45QFQc23sBHMBLg=";
        };
        "x86_64-linux" = {
          name = "linux-x86_64";
          hash = "sha256-cvcSiN8LWVO6Y670j5lx7VafoWh7EfIFNdmhmm6dpmg=";
        };
      };
      systems = builtins.attrNames assets;
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (system: pkgs:
        let asset = assets.${system}; in
        rec {
          velarun = pkgs.stdenv.mkDerivation {
            pname = "velarun";
            inherit version;

            src = pkgs.fetchurl {
              url = "https://github.com/sternnebel/velarun-releases/releases/download/v${version}/velarun-${version}-${asset.name}.tar.gz";
              inherit (asset) hash;
            };

            sourceRoot = ".";
            dontConfigure = true;
            dontBuild = true;

            nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.autoPatchelfHook ];
            buildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.stdenv.cc.cc.lib pkgs.zlib ];

            installPhase = ''
              runHook preInstall
              install -Dm755 "$(find . -type f -name velarun | head -n1)" $out/bin/velarun
              ln -s velarun $out/bin/work-autopilot
              ln -s velarun $out/bin/autopilot
              runHook postInstall
            '';

            # VelaRun shells out to the user's own CLIs.
            propagatedBuildInputs = [ pkgs.git pkgs.gh ];

            meta = {
              description = "Local-first flight deck for reviewed, CI-green pull requests (Claude & Codex)";
              homepage = "https://velarun.sternnebel.com";
              license = pkgs.lib.licenses.unfree;
              mainProgram = "velarun";
              platforms = systems;
              sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
            };
          };
          default = velarun;
        });

      apps = forAllSystems (system: pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${system}.velarun}/bin/velarun";
        };
      });
    };
}
