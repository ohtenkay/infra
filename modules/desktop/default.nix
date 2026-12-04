{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.desktop = {
    imports = [
      nixos.niri
      nixos.kitty
      nixos.rex
      nixos.tailscale-desktop
      nixos.firefox
      nixos.nordvpn-desktop
      nixos.greeter
      nixos.audio
      nixos.bluetooth
      nixos.ddcutil
      nixos.noctalia
    ];
  };
}
