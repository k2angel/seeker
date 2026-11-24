{
  description = "A basic flake with a shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            rustc
            cargo
            clippy
            rust-analyzer
            sqlite
            openssl
          ];
        };

        packages.default = pkgs.rustPlatform.buildRustPackage {
          pname = "seeker";
          version = "0.2.1";
          src = ./.;

          cargoLock = {
            lockFile = ./Cargo.lock;
          };

          nativeBuildInputs = with pkgs; [
            pkg-config
          ];

          buildInputs = with pkgs; [
            sqlite
            openssl
            zstd
            aws-lc
          ];

          checkFlags = [
            "--skip=database_insert_test"
            "--skip=build_song_test"
            "--skip=import_chart_test"
            "--skip=import_directory_test"
            "--skip=parse_chart_test"
            "--skip=parse_header_test"
          ];
        };
      }
    );
}
