{
  description = "Factory CLI (droid)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        
        version = "0.26.7";
        
        sources = {
          x86_64-linux = {
            url = "https://downloads.factory.ai/factory-cli/releases/${version}/linux/x64-baseline/droid";
            sha256 = "772018c480d370ac5a10ac7426576988d3ad1355c8cddaf2f8e18b18d6fd51ec";
          };
          aarch64-linux = {
            url = "https://downloads.factory.ai/factory-cli/releases/${version}/linux/arm64/droid";
            sha256 = "1edb488877e7fbd9deda776c9bfe2898a6b57423c7bfcc1dab5457ed165585a1";
          };
          x86_64-darwin = {
            url = "https://downloads.factory.ai/factory-cli/releases/${version}/darwin/x64-baseline/droid";
            sha256 = "6804905ad5d14037e2dcedb67992ef3d52486be634e64830bae871255397c36f";
          };
          aarch64-darwin = {
            url = "https://downloads.factory.ai/factory-cli/releases/${version}/darwin/arm64/droid";
            sha256 = "25435b3c0c521d2cb0af1ac6235401369573a080224204055012ecae8e192b27";
          };
        };

        srcInfo = sources.${system} or (throw "Unsupported system: ${system}");

      in
      {
        packages.default = let
          # The raw binary, unpatched
          droid-raw = pkgs.stdenv.mkDerivation {
            pname = "droid-raw";
            inherit version;
            src = pkgs.fetchurl {
              url = srcInfo.url;
              sha256 = srcInfo.sha256;
            };
            dontUnpack = true;
            dontFixup = true; # Important: Prevent stripping which breaks Bun's trailer
            installPhase = "install -Dm755 $src $out/bin/droid";
            
            meta = with pkgs.lib; {
              description = "Factory CLI";
              homepage = "https://app.factory.ai";
              license = licenses.unfree;
              platforms = builtins.attrNames sources;
              mainProgram = "droid";
            };
          };
        in
          if pkgs.stdenv.isLinux then
            pkgs.buildFHSEnv {
              name = "droid";
              targetPkgs = pkgs: [ 
                pkgs.ripgrep 
                pkgs.zlib
                pkgs.openssl
              ];
              runScript = pkgs.writeShellScript "droid-launcher" ''
                mkdir -p "$HOME/.factory/bin"
                ln -sf "${pkgs.ripgrep}/bin/rg" "$HOME/.factory/bin/rg"
                exec "${droid-raw}/bin/droid" "$@"
              '';
              meta = droid-raw.meta;
            }
          else
            pkgs.stdenv.mkDerivation {
              pname = "droid";
              inherit version;
              src = droid-raw.src;
              dontUnpack = true;
              dontStrip = true; # Prevent stripping on Darwin too
              nativeBuildInputs = [ pkgs.makeWrapper ];
              installPhase = ''
                install -Dm755 $src $out/bin/droid
                wrapProgram $out/bin/droid \
                  --run "mkdir -p \$HOME/.factory/bin" \
                  --run "ln -sf ${pkgs.ripgrep}/bin/rg \$HOME/.factory/bin/rg" \
                  --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.ripgrep ]}
              '';
              meta = droid-raw.meta;
            };
            
        formatter = pkgs.nixpkgs-fmt;
      }
    );
}
