{ inputs, ... }:
{
  flake.modules.nixos.rex = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.rex-rune
    ];

    users.users.ondrej.linger = true;

    home-manager.users.ondrej = {
      imports = [ inputs.rex.homeManagerModules.default ];

      services.rex = {
        enable = true;
        tailscale = {
          enable = true;
          hostname = "nixblade-rex";
        };
      };
    };
  };
}
