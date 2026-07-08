{config, pkgs, lib, ...}: let
  inherit (lib) getExe getExe' mkEnableOption mkIf mkOption;
  inherit (lib.types) float str;
in {
  options = {
    meow.desktop.niri = {
      enable = mkEnableOption "enable niri wm";

      monitor = mkOption {
        type = str;
        default = "";
        description = "monitor name, e.g. eDP-1";
      };

      scale = mkOption {
        type = float;
        default = 1.0;
        description = "scale of monitor";
      };
    };
  };

  config = mkIf (config.meow.desktop.enable && config.meow.desktop.niri.enable) {
    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      config = {
        common.default = ["gtk"];
      };
    };

    programs.niri.enable = true;

    home-manager.users.carter = {...}: {
      services.awww.enable = true;
      services.playerctld.enable = true;
      services.swayosd = {
        enable = true;
        topMargin = 0.9;
      };

      xdg.configFile."niri/config.kdl".text = let
        swayosdc = getExe' pkgs.swayosd "swayosd-client";
        playerctl = getExe pkgs.playerctl;
        brightnessctl = getExe pkgs.brightnessctl;
        xwayland-satellite = getExe pkgs.xwayland-satellite;
        config' = config.meow.desktop.niri;
      in ''
        output "${config'.monitor}" {
          scale ${toString config'.scale}
        }

        input {
          keyboard {
            numlock
          }

          touchpad {
            dwt
            drag true
            natural-scroll
            scroll-factor 0.4
          }

          mouse {
            accel-profile "flat"
          }

          disable-power-key-handling
          warp-mouse-to-focus
        }

        layout {
          focus-ring {
            on
            width 3
            active-color "#cba6f7"
            inactive-color "#cba6f7"
            urgent-color "#f2cdcd"
          }

          shadow {
            on
            softness 0
            spread 0
            offset x=6 y=6
            draw-behind-window true
            color "#3132447f"
          }
        }

        prefer-no-csd

        xwayland-satellite {
          path "${xwayland-satellite}"
        }

        cursor {
          hide-when-typing
        }

        binds {
          Mod+T     { spawn "alacritty"; }
          Mod+W     { spawn "firefox"; }
          Mod+S     { spawn "vesktop"; }
          Mod+D     { spawn "fuzzel"; }
          Mod+Alt+L { spawn "swaylock"; }
          Mod+F7    { spawn-sh "${playerctl} play-pause"; }
          Mod+F8    { spawn-sh "${swayosdc} --output-volume mute-toggle"; }
          Mod+F9    { spawn-sh "${playerctl} previous"; }
          Mod+F10   { spawn-sh "${playerctl} next"; }
          Mod+F11   { spawn-sh "${swayosdc} --output-volume -3"; }
          Mod+F12   { spawn-sh "${swayosdc} --output-volume 3"; }

          XF86MonBrightnessDown { spawn-sh "${brightnessctl} s 10%-"; }
          XF86MonBrightnessUp   { spawn-sh "${brightnessctl} s +10%"; }

          Print      { screenshot; }
          Ctrl+Print { screenshot-screen; }
          Alt+Print  { screenshot-window; }

          // easy to press intentionally, but hard accidentally
          // (next is page down)
          Mod+Shift+Alt+Next { spawn "poweroff"; }

          // (most) defaults
          Mod+Shift+Slash { show-hotkey-overlay; }

          Mod+O repeat=false { toggle-overview; }
          Mod+Q repeat=false { close-window; }

          Mod+Left  { focus-column-left; }
          Mod+Down  { focus-window-down; }
          Mod+Up    { focus-window-up; }
          Mod+Right { focus-column-right; }
          Mod+H     { focus-column-left; }
          Mod+J     { focus-window-down; }
          Mod+K     { focus-window-up; }
          Mod+L     { focus-column-right; }

          Mod+Ctrl+Left  { move-column-left; }
          Mod+Ctrl+Down  { move-window-down; }
          Mod+Ctrl+Up    { move-window-up; }
          Mod+Ctrl+Right { move-column-right; }
          Mod+Ctrl+H     { move-column-left; }
          Mod+Ctrl+J     { move-window-down; }
          Mod+Ctrl+K     { move-window-up; }
          Mod+Ctrl+L     { move-column-right; }

          Mod+Home { focus-column-first; }
          Mod+End  { focus-column-last; }
          Mod+Ctrl+Home { move-column-to-first; }
          Mod+Ctrl+End  { move-column-to-last; }

          //Mod+Shift+Left  { focus-monitor-left; }
          //Mod+Shift+Down  { focus-monitor-down; }
          //Mod+Shift+Up    { focus-monitor-up; }
          //Mod+Shift+Right { focus-monitor-right; }
          //Mod+Shift+H     { focus-monitor-left; }
          //Mod+Shift+J     { focus-monitor-down; }
          //Mod+Shift+K     { focus-monitor-up; }
          //Mod+Shift+L     { focus-monitor-right; }

          //Mod+Shift+Ctrl+Left  { move-column-to-monitor-left; }
          //Mod+Shift+Ctrl+Down  { move-column-to-monitor-down; }
          //Mod+Shift+Ctrl+Up    { move-column-to-monitor-up; }
          //Mod+Shift+Ctrl+Right { move-column-to-monitor-right; }
          //Mod+Shift+Ctrl+H     { move-column-to-monitor-left; }
          //Mod+Shift+Ctrl+J     { move-column-to-monitor-down; }
          //Mod+Shift+Ctrl+K     { move-column-to-monitor-up; }
          //Mod+Shift+Ctrl+L     { move-column-to-monitor-right; }

          Mod+Page_Down      { focus-workspace-down; }
          Mod+Page_Up        { focus-workspace-up; }
          Mod+U              { focus-workspace-down; }
          Mod+I              { focus-workspace-up; }
          Mod+Ctrl+Page_Down { move-column-to-workspace-down; }
          Mod+Ctrl+Page_Up   { move-column-to-workspace-up; }
          Mod+Ctrl+U         { move-column-to-workspace-down; }
          Mod+Ctrl+I         { move-column-to-workspace-up; }

          Mod+Shift+Page_Down { move-workspace-down; }
          Mod+Shift+Page_Up   { move-workspace-up; }
          Mod+Shift+U         { move-workspace-down; }
          Mod+Shift+I         { move-workspace-up; }

          Mod+WheelScrollDown      cooldown-ms=150 { focus-workspace-down; }
          Mod+WheelScrollUp        cooldown-ms=150 { focus-workspace-up; }
          Mod+Ctrl+WheelScrollDown cooldown-ms=150 { move-column-to-workspace-down; }
          Mod+Ctrl+WheelScrollUp   cooldown-ms=150 { move-column-to-workspace-up; }

          Mod+WheelScrollRight      { focus-column-right; }
          Mod+WheelScrollLeft       { focus-column-left; }
          Mod+Ctrl+WheelScrollRight { move-column-right; }
          Mod+Ctrl+WheelScrollLeft  { move-column-left; }

          Mod+Shift+WheelScrollDown      { focus-column-right; }
          Mod+Shift+WheelScrollUp        { focus-column-left; }
          Mod+Ctrl+Shift+WheelScrollDown { move-column-right; }
          Mod+Ctrl+Shift+WheelScrollUp   { move-column-left; }

          Mod+1 { focus-workspace 1; }
          Mod+2 { focus-workspace 2; }
          Mod+3 { focus-workspace 3; }
          Mod+4 { focus-workspace 4; }
          Mod+5 { focus-workspace 5; }
          Mod+6 { focus-workspace 6; }
          Mod+7 { focus-workspace 7; }
          Mod+8 { focus-workspace 8; }
          Mod+9 { focus-workspace 9; }
          Mod+Ctrl+1 { move-column-to-workspace 1; }
          Mod+Ctrl+2 { move-column-to-workspace 2; }
          Mod+Ctrl+3 { move-column-to-workspace 3; }
          Mod+Ctrl+4 { move-column-to-workspace 4; }
          Mod+Ctrl+5 { move-column-to-workspace 5; }
          Mod+Ctrl+6 { move-column-to-workspace 6; }
          Mod+Ctrl+7 { move-column-to-workspace 7; }
          Mod+Ctrl+8 { move-column-to-workspace 8; }
          Mod+Ctrl+9 { move-column-to-workspace 9; }

          Mod+BracketLeft  { consume-or-expel-window-left; }
          Mod+BracketRight { consume-or-expel-window-right; }

          Mod+Comma  { consume-window-into-column; }
          Mod+Period { expel-window-from-column; }

          Mod+R { switch-preset-column-width; }
          Mod+Shift+R { switch-preset-window-height; }
          Mod+Ctrl+R { reset-window-height; }
          Mod+F { maximize-column; }
          Mod+Shift+F { fullscreen-window; }

          Mod+M { maximize-window-to-edges; }
          Mod+Ctrl+F { expand-column-to-available-width; }

          Mod+C { center-column; }
          Mod+Ctrl+C { center-visible-columns; }

          Mod+Minus { set-column-width "-10%"; }
          Mod+Equal { set-column-width "+10%"; }

          Mod+Shift+Minus { set-window-height "-10%"; }
          Mod+Shift+Equal { set-window-height "+10%"; }

          Mod+V       { toggle-window-floating; }
          Mod+Shift+V { switch-focus-between-floating-and-tiling; }

          Mod+Escape allow-inhibiting=false { toggle-keyboard-shortcuts-inhibit; }

          Mod+Shift+E { quit; }
          Ctrl+Alt+Delete { quit; }
        }
      '';
    };
  };
}
