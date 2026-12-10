{ pkgs, lib }:
{
  enable = true;
  wrapperFeatures.gtk = true;
  checkConfig = false;
  config =
    let
      modifier = "Mod4";
      ipc = "noctalia msg";

      vrrFullscreen = pkgs.writeShellApplication {
        name = "sway-vrr-fullscreen";

        runtimeInputs = [
          pkgs.jq
          pkgs.sway
        ];

        text = ''
          output_vrr_whitelist=(
            "DP-1"
            "DP-2"
            "eDP-1"
            "eDP-2"
          )

          is_whitelisted() {
            local candidate="$1"

            for output in "''${output_vrr_whitelist[@]}"; do
              [[ "$output" == "$candidate" ]] && return 0
            done

            return 1
          }

          update_vrr() {
            local outputs_json
            local tree_json

            outputs_json=$(swaymsg -r -t get_outputs)
            tree_json=$(swaymsg -r -t get_tree)

            while IFS= read -r output; do
              is_whitelisted "$output" || continue

              local status
              local fullscreen

              status=$(jq -r \
                --arg output "$output" \
                '.[] | select(.name == $output) | .adaptive_sync_status' \
                <<< "$outputs_json")

              fullscreen=$(jq -r \
                --arg output "$output" \
                '[
                  .[] 
                  | select(.type == "output" and .name == $output)
                  | ..
                  | objects
                  | select((.fullscreen_mode? // 0) > 0)
                ] | length > 0' \
                <<< "$tree_json")

              if [[ "$fullscreen" == "true" && "$status" == "disabled" ]]; then
                swaymsg output "$output" adaptive_sync on
              elif [[ "$fullscreen" == "false" && "$status" == "enabled" ]]; then
                swaymsg output "$output" adaptive_sync off
              fi

            done < <(jq -r '.[].name' <<< "$outputs_json")
          }

          # Establish the initial state
          update_vrr

          # React to window and workspace changes
          swaymsg -t subscribe -m '[ "window", "workspace" ]' |
            while IFS= read -r _; do
              sleep 0.1
              update_vrr
            done
        '';
      };
    in
    {
      modifier = modifier;
      terminal = "kitty";
      menu = "${ipc} panel-toggle launcher";
      bars = [ ];
      input = {
        "type:touchpad" = {
          dwt = "disabled";
          tap = "enabled";
          tap_button_map = "lrm";
          natural_scroll = "enabled";
          drag_lock = "disabled";
          accel_profile = "adaptive";
          pointer_accel = "0.2";
        };
      };
      output = {
        "*" = {
          adaptive_sync = "off";
          render_bit_depth = "10";
        };
      };
      startup = [
        { command = "${pkgs.autotiling-rs}/bin/autotiling-rs"; }
        { command = "${pkgs.sway-audio-idle-inhibit}/bin/sway-audio-idle-inhibit"; }
        { command = "noctalia"; }
        {
          command = "${pkgs.gnome-keyring}/bin/gnome-keyring-daemon --start --foreground --components=secrets";
        }
        { command = "${pkgs.swayidle}/bin/swayidle -w"; }

        {
          command = "${vrrFullscreen}/bin/sway-vrr-fullscreen";
        }
      ];
      gaps = {
        inner = 10;
        outer = 0;
      };
      window = {
        border = 2;
        titlebar = false;
        commands = [
          {
            command = "floating enable";
            criteria = {
              app_id = "vesktop";
            };
          }
          {
            command = "floating enable";
            criteria = {
              class = "vesktop";
            };
          }
          {
            command = "floating enable";
            criteria = {
              window_role = "spotify";
            };
          }
          {
            command = "floating enable";
            criteria = {
              class = "steam";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "org.gnome.Calendar";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "org.pulseaudio.pavucontrol";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "org.gnome.Nautilus";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "dev.alextren.Spot";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "lazap";
            };
          }
          {
            command = "floating enable";
            criteria = {
              class = "lazap";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "io.github.nokse22.high-tide";
            };
          }
          {
            command = "floating enable";
            criteria = {
              class = "tidal-hifi";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "swayimg";
            };
          }
          {
            command = "floating enable";
            criteria = {
              app_id = "EpicGamesLauncher";
            };
          }
        ];
      };
      keybindings = lib.mkOptionDefault {
        "${modifier}+v" = "exec ${ipc} panel-toggle clipboard";
        "${modifier}+s" = "exec ${ipc} panel-toggle control-center";
        "${modifier}+comma" = "exec ${ipc} settings-toggle";
        "${modifier}+Shift+r" = "exec ${ipc} config-reload";

        "--locked XF86AudioRaiseVolume" = "exec ${ipc} volume-up";
        "--locked XF86AudioLowerVolume" = "exec ${ipc} volume-down";
        "--locked XF86AudioMute" = "exec ${ipc} volume-mute";
        "--locked XF86MonBrightnessUp" = "exec ${ipc} brightness-up";
        "--locked XF86MonBrightnessDown" = "exec ${ipc} brightness-down";

        "${modifier}+Shift+s" = "exec selection=$(slurp) && grim -g \"$selection\" - | wl-copy";

        "Print" =
          "exec grimshot save output - | tee ~/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy";
      };
      colors = {
        focused = {
          border = "#f38ba8";
          background = "#89b4fa";
          text = "#ffffff";
          indicator = "#f38ba8";
          childBorder = "#f38ba8";
        };
        focusedInactive = {
          border = "#585b70";
          background = "#585b70";
          text = "#cdd6f4";
          indicator = "#585b70";
          childBorder = "#585b70";
        };
        unfocused = {
          border = "#313244";
          background = "#313244";
          text = "#a6adc8";
          indicator = "#313244";
          childBorder = "#313244";
        };
      };
    };
  extraConfig = ''
    primary_selection disabled

    for_window [class="^.*"] border pixel 2
    for_window [app_id="^.*"] border pixel 2
    for_window [app_id="^.*"] inhibit_idle fullscreen
    for_window [class="^.*"] inhibit_idle fullscreen
  '';
}
