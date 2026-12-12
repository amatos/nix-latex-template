{
  description = "Template for building LaTeX documents with Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-hooks = {
      url = "github:amatos/nix-hooks";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-hooks,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # The document's entry point, without the .tex extension
      document = "main";

      # The TeX Live set used for the build and the dev shell. Add the CTAN
      # packages the document needs here, e.g. `ps.biblatex ps.biber`.
      texliveFor =
        pkgs:
        pkgs.texliveSmall.withPackages (
          ps: with ps; [
            latexmk
          ]
        );
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          name = document;
          src = self;
          nativeBuildInputs = [ (texliveFor pkgs) ];

          # Same PDF from the same commit: fix the embedded dates and IDs
          env = {
            SOURCE_DATE_EPOCH = toString self.lastModified;
            FORCE_SOURCE_DATE = "1";
          };

          buildPhase = ''
            runHook preBuild
            export HOME=$TMPDIR TEXMFVAR=$TMPDIR/texmf-var
            latexmk -interaction=nonstopmode -halt-on-error ${document}.tex
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm644 build/${document}.pdf $out/${document}.pdf
            runHook postInstall
          '';
        };
      });

      checks = forAllSystems (
        pkgs:
        let
          inherit (pkgs.stdenv.hostPlatform) system;
        in
        {
          document = self.packages.${system}.default;
          pre-commit = nix-hooks.lib.mkHooks {
            inherit system;
            src = self;
          };
        }
      );

      devShells = forAllSystems (
        pkgs:
        let
          hooks = self.checks.${pkgs.stdenv.hostPlatform.system}.pre-commit;
        in
        {
          default = pkgs.mkShellNoCC {
            inherit (hooks) shellHook;
            packages = [ (texliveFor pkgs) ] ++ hooks.enabledPackages;
          };
        }
      );

      templates.default = {
        path = ./.;
        description = "A LaTeX document built with latexmk and TeX Live from nixpkgs";
      };

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
