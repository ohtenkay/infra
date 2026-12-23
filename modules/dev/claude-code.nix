{ ... }:
{
  flake.modules.nixos.dev =
    { pkgs, ... }:
    let
      statusline = pkgs.writeShellApplication {
        name = "claude-statusline";
        runtimeInputs = with pkgs; [
          jq
          git
        ];
        text = /* bash */ ''
          # Claude Code status line: directory, git branch, model, effort, context left,
          # 5h and weekly usage left.
          # Reads the session JSON on stdin. jq and git come from the Nix wrapper.

          input=$(cat)

          field() { jq -r "$1 // empty" <<<"$input"; }

          cwd=$(field '.workspace.current_dir // .cwd')
          ctx_left=$(field '.context_window.remaining_percentage')
          five_used=$(field '.rate_limits.five_hour.used_percentage')
          five_reset=$(field '(.rate_limits.five_hour.resets_at // empty) | floor')
          week_used=$(field '.rate_limits.seven_day.used_percentage')
          model=$(field '.model.display_name')
          effort=$(field '.effort.level')

          blue=$'\033[34m' gray=$'\033[90m' reset=$'\033[0m'
          magenta=$'\033[35m' green=$'\033[32m' yellow=$'\033[33m' red=$'\033[31m'

          # Colour a "percent left" value: green above 50, yellow above 20, red otherwise.
          left() {
            local label=$1 pct
            pct=$(printf '%.0f' "$2")
            local colour=$green
            ((pct <= 50)) && colour=$yellow
            ((pct <= 20)) && colour=$red
            printf '%s%s %s%%%s' "$colour" "$label" "$pct" "$reset"
          }

          # Time until a Unix timestamp, e.g. "1h20m" or "45m".
          until_time() {
            local secs=$(($1 - $(date +%s)))
            ((secs < 0)) && secs=0
            local h=$((secs / 3600)) m=$((secs % 3600 / 60))
            if ((h > 0)); then printf '%dh%02dm' "$h" "$m"; else printf '%dm' "$m"; fi
          }

          parts=()

          # Model and effort.
          head=""
          [[ -n $model ]] && head="''${magenta}''${model}''${reset}"
          [[ -n $effort ]] && head+=" ''${gray}''${effort}''${reset}"
          [[ -n $head ]] && parts+=("''${head# }")

          # Directory and git branch.
          loc="''${blue}''${cwd/#$HOME/\~}''${reset}"
          if branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null ||
            git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null); then
            loc+=" ''${gray}''${branch}''${reset}"
          fi
          parts+=("$loc")

          # Context and usage left.
          [[ -n $ctx_left ]] && parts+=("$(left ctx "$ctx_left")")
          if [[ -n $five_used ]]; then
            five="$(left 5h "$(jq -n "100 - $five_used")")"
            [[ -n $five_reset ]] && five+=" ''${gray}resets $(until_time "$five_reset")''${reset}"
            parts+=("$five")
          fi
          [[ -n $week_used ]] && parts+=("$(left wk "$(jq -n "100 - $week_used")")")

          out=$(printf '%s  ' "''${parts[@]}")
          out=''${out%  }

          printf '%s' "$out"
        '';
      };
    in
    {
      home-manager.users.ondrej =
        { lib, ... }:
        {
          programs.claude-code = {
            enable = true;
            # Merge into a writable settings.json so /theme, /config etc. keep working.
            mutableSettings = true;
            settings = {
              theme = "auto";
              attribution = {
                commit = "";
                pr = "";
                sessionUrl = false;
              };
              statusLine = {
                type = "command";
                command = "${statusline}/bin/claude-statusline";
              };
            };
          };

          # Vim mode lives in ~/.claude.json (app state), not settings.json,
          # so set just that key and leave the rest of the file alone.
          home.activation.claudeCodeVimMode = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            f="$HOME/.claude.json"
            if [ -f "$f" ]; then
              tmp=$(mktemp)
              ${pkgs.jq}/bin/jq '.editorMode = "vim"' "$f" > "$tmp" && cat "$tmp" > "$f"
              rm -f "$tmp"
            else
              echo '{"editorMode":"vim"}' > "$f"
              chmod 600 "$f"
            fi
          '';
        };
    };
}
