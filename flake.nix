{
  description = "Jim Fowler's curriculum vitae, written in a Haskell DSL";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # YYYYMMDDhhmmss of the last commit, so the "as of" date in the
      # footer is reproducible rather than whenever the build happened.
      asOf =
        let d = self.lastModifiedDate or "19700101000000";
        in "${builtins.substring 0 4 d}-${builtins.substring 4 2 d}";

      perSystem = pkgs: rec {
        # Only what the Haskell build needs; editing notes or old files
        # in the repository does not trigger a rebuild.
        src = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [
            ./curriculum-vitae.cabal
            ./src
            ./vita
            ./test
            ./assets
            ./swisscv/swisscv.cls
            ./papers.bib
            ./other-papers.bib
          ];
        };

        haskellPackages = pkgs.haskellPackages;

        # The `cv` executable: the DSL library plus the CV's content.
        builder = pkgs.haskell.lib.compose.justStaticExecutables
          (haskellPackages.callCabal2nix "curriculum-vitae" src { });

        # XeLaTeX with exactly the packages swisscv.cls needs.
        tex = pkgs.texliveSmall.withPackages (ps: with ps; [
          xetex
          fontspec
          needspace
          kvoptions
          etoolbox
          xcolor
          geometry
          hyperref
          amsfonts
          biblatex # only for swisscv/cv.tex, the sample that uses biber
          biber
        ]);

        # swisscv.cls asks fontconfig for IBM Plex by name.
        fonts = pkgs.makeFontsConf { fontDirectories = [ pkgs.ibm-plex ]; };

        # `cv` with TeX and fonts on hand: what `nix run` executes.
        cv = pkgs.writeShellApplication {
          name = "cv";
          runtimeInputs = [ tex ];
          text = ''
            export FONTCONFIG_FILE=${fonts}
            exec ${builder}/bin/cv "$@"
          '';
        };

        # The finished documents: result/cv.pdf, result/cv.html, ...
        documents = pkgs.runCommand "curriculum-vitae-documents"
          { nativeBuildInputs = [ cv ]; }
          ''
            export HOME=$TMPDIR
            cv --out $out --date ${asOf} --fragment
          '';
      };
    in
    {
      packages = forAllSystems (pkgs:
        let p = perSystem pkgs; in {
          default = p.documents;
          inherit (p) documents builder cv;
        });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${(perSystem pkgs).cv}/bin/cv";
        };
      });

      devShells = forAllSystems (pkgs:
        let p = perSystem pkgs; in {
          default = p.haskellPackages.shellFor {
            packages = _: [ (p.haskellPackages.callCabal2nix "curriculum-vitae" p.src { }) ];
            nativeBuildInputs = [
              pkgs.cabal-install
              p.haskellPackages.haskell-language-server
              pkgs.ghcid
              p.tex
            ];
            FONTCONFIG_FILE = p.fonts;
          };
        });

      checks = forAllSystems (pkgs: { inherit (perSystem pkgs) documents; });
    };
}
