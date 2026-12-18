{ inputs, ... }:
{
  flake.modules.nixos.rex = { pkgs, ... }: {
    nix.settings = {
      extra-substituters = [ "https://rex-rune.cachix.org" ];
      extra-trusted-public-keys = [ "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E=" ];
    };

    environment.systemPackages = [
      inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.rex-rune
    ];

    users.users.ondrej.linger = true;

    home-manager.users.ondrej = { config, lib, osConfig, ... }: {
      imports = [ inputs.rex.homeManagerModules.default ];

      home.sessionVariables.TERMINAL = "rex-rune";

      xdg.terminal-exec = {
        enable = true;
        settings.default = [
          "dev.shuv.rex-rune.desktop"
          "kitty.desktop"
        ];
      };

      xdg.configFile."rex-rune/shortcuts.json".source = ../../external-configs/rex-rune/shortcuts.json;

      xdg.configFile."rex-rune/themes/kanagawa-dragon.toml".source =
        pkgs.replaceVars ../../external-configs/rex-rune/themes/kanagawa-dragon.toml
          {
            inherit (config.lib.stylix.colors.withHashtag)
              base00
              base01
              base02
              base03
              base05
              base07
              base08
              base0A
              base0B
              base0C
              base0D
              base0E
              ;
          };

      # Rex Rune stores preferences and mutable workspace state in the same file.
      home.activation.rexRunePreferences =
        let
          preferences = ../../external-configs/rex-rune/preferences.json;
          mergePreferences = pkgs.writeShellScript "rex-rune-preferences" ''
            set -euo pipefail
            workspace=$1
            mkdir -p -- "$(dirname -- "$workspace")"

            source=/dev/null
            if [[ -e "$workspace" ]]; then
              source=$workspace
            fi

            temporary=$(mktemp -- "$workspace.XXXXXX")
            trap 'rm -f -- "$temporary"' EXIT
            ${lib.getExe pkgs.jq} -ne --slurpfile current "$source" --slurpfile preferences ${preferences} \
              --arg local_endpoint "unix://''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/rex/server.sock" \
              --arg local_label ${lib.escapeShellArg osConfig.networking.hostName} '
              (if ($current | length) == 0 then $preferences[0]
              elif ($current | length) == 1 and ($current[0] | type) == "object" then
                $current[0] * $preferences[0]
              else error("Rex Rune workspace must contain a JSON object")
              end)
              | .hosts |= ((. // [{label: $local_label, endpoint: $local_endpoint}])
                | map(if .endpoint == $local_endpoint then .remote_control = true else . end))
            ' > "$temporary"

            if ! cmp -s -- "$temporary" "$workspace"; then
              mv -f -- "$temporary" "$workspace"
            fi
          '';
        in
        lib.hm.dag.entryAfter [ "linkGeneration" ] ''
          run ${mergePreferences} ${lib.escapeShellArg "${config.xdg.configHome}/rex-rune/workspace.json"}
        '';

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
