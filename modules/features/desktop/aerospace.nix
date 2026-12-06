{
  flake.darwinModules.aerospace = {
    services.aerospace = {
      enable = true;

      settings = {
        default-root-container-layout = "tiles";
        default-root-container-orientation = "auto";

        enable-normalization-flatten-containers = true;
        enable-normalization-opposite-orientation-for-nested-containers = true;

        gaps = {
          inner.horizontal = 2;
          inner.vertical = 2;
          outer.left = 2;
          outer.right = 2;
          outer.top = 2;
          outer.bottom = 2;
        };
        on-window-detected = [
          {
            "if" = {
              app-id = "com.apple.Spotlight";
            };
            run = [ "layout floating" ];
          }
        ];
        mode.main.binding = {
          # Focus windows
          alt-h = "focus left";
          alt-j = "focus down";
          alt-k = "focus up";
          alt-l = "focus right";

          # Move windows
          alt-shift-h = "move left";
          alt-shift-j = "move down";
          alt-shift-k = "move up";
          alt-shift-l = "move right";

          # Resize and balance
          alt-minus = "resize smart -50";
          alt-equal = "resize smart +50";
          alt-shift-equal = "balance-sizes";

          # Workspace switching
          alt-1 = "workspace 1";
          alt-2 = "workspace 2";
          alt-3 = "workspace 3";
          alt-4 = "workspace 4";
          alt-5 = "workspace 5";

          # Previous workspace
          alt-grave = "workspace-back-and-forth";

          # Move windows to workspaces
          alt-shift-1 = "move-node-to-workspace 1";
          alt-shift-2 = "move-node-to-workspace 2";
          alt-shift-3 = "move-node-to-workspace 3";
          alt-shift-4 = "move-node-to-workspace 4";
          alt-shift-5 = "move-node-to-workspace 5";

          # Layouts
          alt-slash = "layout tiles horizontal vertical";
          alt-comma = "layout accordion horizontal vertical";
          alt-shift-space = "layout floating tiling";

          # Fullscreen
          alt-f = "fullscreen";

          # Temporarily disable window management
          alt-shift-backslash = "enable toggle";

          # Close focused window
          alt-q = "close --quit-if-last-window";

          # Reload configuration
          alt-shift-r = "reload-config";
        };
      };
    };
  };
}
