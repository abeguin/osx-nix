{
  inputs = {
    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Prebuilt database for nix-index and comma
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  # Flake outputs
  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      nix-darwin,
      ...
    }:
    let
      user = "afo";
      user_uid = 501;
      system = "aarch64-darwin";
      hostname = "Arnauds-MacBook-Pro";
      git_name = "Arnaud Fontaine";
      git_email = "afontaine@kleis.ch";
      # Location of this repository, for nh and nixd
      flake_path = "/Users/${user}/repos/afo/osx-nix";
    in
    {
      darwinConfigurations = (
        import ./darwin {
          inherit (nixpkgs) lib;
          inherit
            inputs
            nixpkgs
            nixpkgs-unstable
            home-manager
            nix-darwin
            user
            user_uid
            system
            hostname
            git_name
            git_email
            flake_path
            ;
        }
      );
    };
}
