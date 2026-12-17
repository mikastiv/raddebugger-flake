{
  description = "RAD Debugger flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      perSystem = { pkgs, ... }: {
        packages.default = pkgs.stdenv.mkDerivation (finalAttrs: {
          pname = "raddebugger";
          version = "0.9.29-alpha";

          src = pkgs.fetchFromGitHub {
            owner = "EpicGames";
            repo = "raddebugger";
            rev = "9414b652811e337ab39509e00668be7acba267cf";
            sha256 = "sha256-MO3z1htzgukb/5x+R4w21NltA0JWgr82DPhar5ASVrs=";
          };

          buildInputs = with pkgs; [
            freetype
            libX11
            libXext
            libXfixes
            libXrandr
            libGL
            libglvnd
            llvm
          ];

          nativeBuildInputs = [ pkgs.copyDesktopItems ];

          postPatch = ''
            substituteInPlace build.sh \
              --replace-fail 'git describe --always --dirty' 'echo ${finalAttrs.version}' \
              --replace-fail 'git rev-parse HEAD' 'echo ${finalAttrs.src.rev or "unknown"}'
          '';

          buildPhase = ''
            runHook preBuild
            bash ./build.sh gcc raddbg
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm755 build/raddbg $out/bin/raddbg
            install -Dm755 data/logo.png $out/share/icons/hicolor/256x256/apps/raddbg.png
            runHook postInstall
          '';

          meta = {
            description = "Debugger for Windows, Linux and macOS";
            homepage = "https://github.com/EpicGames/raddebugger";
            license = pkgs.lib.licenses.mit;
            mainProgram = "raddbg";
            platforms = [ "x86_64-linux" ];
          };

          desktopItems = [
            (pkgs.makeDesktopItem {
              name = "raddbg";
              desktopName = "The RAD Debugger";
              exec = "raddbg %f";
              icon = "raddbg";
              startupWMClass = "RADDBG";
              genericName = "Debugger";

              keywords = [
                "debugger"
                "debug"
                "development"
              ];

              categories = [
                "Development"
                "Debugger"
              ];

              mimeTypes = [
                "application/x-executable"
                "application/x-pie-executable"
              ];
            })
          ];
        });
      };
    };
}
