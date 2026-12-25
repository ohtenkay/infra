{ ... }:
{
  flake.modules.nixos.laptop-networking =
    { pkgs, ... }:
    {
      networking.networkmanager = {
        enable = true;
        plugins = with pkgs; [
          networkmanager-openvpn
        ];
      };

      users.users.ondrej.extraGroups = [
        "networkmanager"
      ];

      environment.systemPackages = with pkgs; [
        wifitui
      ];
    };
}
