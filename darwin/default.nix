{
  inputs,
  home-manager,
  nix-darwin,
  user,
  user_uid,
  system,
  hostname,
  git_name,
  git_email,
  flake_path,
  ...
}:
{
  # MacBook Pro
  "${hostname}" = nix-darwin.lib.darwinSystem {
    inherit system;
    specialArgs = {
      inherit
        inputs
        user
        user_uid
        hostname
        flake_path
        ;
    };
    modules = [
      # MacBook Pro Configuration
      ./configuration.nix
      ./homebrew.nix

      (import ../modules/toad.nix)

      # nix-index with a prebuilt database, and comma (", <command>")
      inputs.nix-index-database.darwinModules.nix-index
      { programs.nix-index-database.comma.enable = true; }

      # Home Manager
      home-manager.darwinModules.home-manager
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          extraSpecialArgs = {
            inherit
              user
              hostname
              git_name
              git_email
              flake_path
              ;
          };
          users.${user} = {
            imports = [
              ./home.nix
              ../modules/home-manager/direnv.nix
              ../modules/home-manager/fastfetch.nix
              ../modules/home-manager/fish.nix
              ../modules/home-manager/git.nix
              ../modules/home-manager/helix.nix
              ../modules/home-manager/ssh.nix
              ../modules/home-manager/signing.nix
              ../modules/home-manager/jj.nix
              ../modules/home-manager/zellij.nix
              ../modules/home-manager/jjui.nix
              ../modules/home-manager/eza.nix
              ../modules/home-manager/yazi.nix
              ../modules/home-manager/meli.nix
              # ../modules/home-manager/notmuch.nix
              ../modules/home-manager/isync.nix
            ];
          };
        };
      }
    ];
  };
}
