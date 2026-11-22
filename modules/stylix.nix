{ inputs, ... }:
{
  flake.modules.nixos.stylix =
    { pkgs, ... }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];

      # TODO: Remove after updating Stylix to include https://github.com/nix-community/stylix/pull/2557.
      home-manager.users.ondrej.stylix.targets.wayprompt.enable = false;

      stylix = {
        enable = true;
        # https://tinted-theming.github.io/tinted-gallery/
        base16Scheme = "${pkgs.base16-schemes}/share/themes/kanagawa-dragon.yaml";
        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font Mono";
          };

          sansSerif = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font Mono";
          };

          serif = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font Mono";
          };

          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
        };
      };
    };
}
