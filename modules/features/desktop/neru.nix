{ inputs, ... }:
{
  flake.darwinModules.neru = {
    imports = [ inputs.neru.darwinModules.default ];
    nixpkgs.overlays = [ inputs.neru.overlays.default ];

    services.neru = {
      enable = true;

      settings = {
        general = {
          passthrough_unbounded_keys = true;
        };

        # Global shortcuts
        hotkeys = {
          "Option+Escape" = "recursive_grid --cursor-selection-mode hold";
          "Option+Tab" = "scroll";
          "Option+Shift+Escape" = "hints --action left_click";

          # Disable unused default launchers
          "Cmd+Shift+Space" = "__disabled__";
          "Cmd+Shift+G" = "__disabled__";
          "Cmd+Shift+C" = "__disabled__";
          "Cmd+Shift+S" = "__disabled__";
        };

        # Virtual cursor
        virtual_pointer.ui = {
          size = 4;
          color = "#FFFFAA22";
        };

        # Mode indicator
        mode_indicator = {
          ui = {
            font_size = 4;
            border_radius = 50;
            border_color = "#00000000";
            border_width = 0;
            padding_x = -1;
            padding_y = -1;
            indicator_x_offset = 10;
            indicator_y_offset = -20;
          };

          scroll = {
            enabled = true;
            text = " ";
            background_color = "#FF00CF55";
          };
        };

        # Sticky modifiers
        sticky_modifiers.ui = {
          indicator_y_offset = -10;
          indicator_x_offset = 0;
          border_width = 0;
          background_color = "#FFFFAA22";
          text_color = "#000000";
        };

        # Scroll mode
        scroll.hotkeys = {
          # Vim-style scrolling
          "j" = "action scroll_down";
          "k" = "action scroll_up";
          "h" = "action scroll_left";
          "l" = "action scroll_right";

          "d" = "action page_down";
          "u" = "action page_up";
          "g" = "action go_top";
          "Shift+G" = "action go_bottom";

          # Alternate navigation
          "t" = "action go_top";
          "b" = "action go_bottom";

          # Mouse positioning
          "," = "action move_mouse --center";
          "." = "recursive_grid --cursor-selection-mode hold";

          # Clicks
          "Space" = [
            "action left_click"
            "idle"
          ];
          "Shift+Space" = "action left_click";
          "Cmd+Space" = [
            "action right_click"
            "idle"
          ];
          "Cmd+Shift+Space" = "action right_click";

          "Shift+M" = "action middle_click";
          "Shift+D" = "action mouse_down";
          "Shift+U" = "action mouse_up";

          # Normal cursor movement: 25px
          "Up" = "action move_mouse_relative --dx=0 --dy=-25";
          "Down" = "action move_mouse_relative --dx=0 --dy=25";
          "Left" = "action move_mouse_relative --dx=-25 --dy=0";
          "Right" = "action move_mouse_relative --dx=25 --dy=0";

          # Fast cursor movement: 150px
          "Cmd+Up" = "action move_mouse_relative --dx=0 --dy=-150";
          "Cmd+Down" = "action move_mouse_relative --dx=0 --dy=150";
          "Cmd+Left" = "action move_mouse_relative --dx=-150 --dy=0";
          "Cmd+Right" = "action move_mouse_relative --dx=150 --dy=0";

          # Fine cursor movement: 5px
          "Shift+Up" = "action move_mouse_relative --dx=0 --dy=-5";
          "Shift+Down" = "action move_mouse_relative --dx=0 --dy=5";
          "Shift+Left" = "action move_mouse_relative --dx=-5 --dy=0";
          "Shift+Right" = "action move_mouse_relative --dx=5 --dy=0";

          # Disable unused defaults
          "Shift+L" = "__disabled__";
          "Shift+R" = "__disabled__";
          "Shift+I" = "__disabled__";
          "gg" = "__disabled__";
        };

        # Recursive grid
        recursive_grid = {
          grid_cols = 5;
          grid_rows = 5;
          keys = "qwertasdfgcvbnmyuiophjkl;";

          min_size_height = 1;
          min_size_width = 1;
          max_depth = 10;

          ui = {
            line_color = "#44000000";
            text_color = "#AAFFFFFF";
            highlight_color = "#11FFFFFF";
          };

          animation = {
            enabled = true;
            duration_ms = 50;
          };

          hotkeys = {
            # Normal movement: 25px
            "Up" = "action move_mouse_relative --dx=0 --dy=-25";
            "Down" = "action move_mouse_relative --dx=0 --dy=25";
            "Left" = "action move_mouse_relative --dx=-25 --dy=0";
            "Right" = "action move_mouse_relative --dx=25 --dy=0";

            # Fast movement: 150px
            "Cmd+Up" = "action move_mouse_relative --dx=0 --dy=-150";
            "Cmd+Down" = "action move_mouse_relative --dx=0 --dy=150";
            "Cmd+Left" = "action move_mouse_relative --dx=-150 --dy=0";
            "Cmd+Right" = "action move_mouse_relative --dx=150 --dy=0";

            # Fine movement: 5px
            "Shift+Up" = "action move_mouse_relative --dx=0 --dy=-5";
            "Shift+Down" = "action move_mouse_relative --dx=0 --dy=5";
            "Shift+Left" = "action move_mouse_relative --dx=-5 --dy=0";
            "Shift+Right" = "action move_mouse_relative --dx=5 --dy=0";

            # Click and exit
            "Space" = [
              "action left_click"
              "idle"
            ];
            "Cmd+Space" = [
              "action right_click"
              "idle"
            ];

            # Click and reset
            "Shift+Space" = [
              "action left_click"
              "action reset"
            ];
            "Cmd+Shift+Space" = [
              "action right_click"
              "action reset"
            ];

            # Mouse buttons and dragging
            "Shift+M" = "action middle_click";
            "Shift+D" = "action mouse_down";
            "Shift+U" = "action mouse_up";

            # Snap to nearest interactive element
            "Tab" = "action snap";

            # Cursor following
            "`" = "toggle-cursor-follow-selection";

            # Mode controls
            "," = "action reset";
            "." = [
              "action move_mouse"
              "scroll"
            ];

            # Vim-style scrolling
            "Ctrl+J" = "action scroll_down";
            "Ctrl+K" = "action scroll_up";
            "Ctrl+H" = "action scroll_left";
            "Ctrl+L" = "action scroll_right";
            "Ctrl+U" = "action page_up";
            "Ctrl+D" = "action page_down";
            "Ctrl+T" = "action go_top";
            "Ctrl+B" = "action go_bottom";
            "Ctrl+M" = "action move_mouse";

            # Disable unused defaults
            "Shift+L" = "__disabled__";
            "Shift+R" = "__disabled__";
            "Shift+I" = "__disabled__";
          };
        };

        # No menu bar icon
        systray.enabled = false;
      };
    };
  };
}
