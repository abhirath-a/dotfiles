{ inputs, lib, ... }:
let
  discoverSkills =
    root:
    let
      entries = builtins.readDir root;
    in
    if builtins.pathExists "${root}/SKILL.md" then
      [ root ]
    else
      lib.concatLists (
        lib.mapAttrsToList (
          name: type:
          if type == "directory" && !(lib.hasPrefix "." name) then discoverSkills "${root}/${name}" else [ ]
        ) entries
      );

  selectSkills =
    root: names:
    builtins.filter (path: builtins.elem (builtins.baseNameOf path) names) (discoverSkills root);
  piModule =
    { pkgs, ... }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
      cliTools = with pkgs; [
        git
        github-cli
        ripgrep
        fd
        ast-grep
        sd
        delta
        jq
        yq-go
        sqlite
        poppler-utils
        curl
        wget
        tree
        just
        gnumake
        cmake
        ninja
        shellcheck
        shfmt
        nixfmt
        python3
        uv
        nodejs_24
        pnpm
        git
        rtk
      ];
      # reactSkills = pkgs.fetchzip {
      #   url = "https://codeload.github.com/vercel-labs/agent-skills/tar.gz/5a37a6329fbad3666c3207392a6a7c0110e92efb";
      #   extension = "tar.gz";
      #
      #   hash = "sha256-gGacyJJnu1wf2y1CKGVjIyVbTOBnkly2ouYQSbgPb0E=";
      # };
      # anthropicSkills = pkgs.fetchzip {
      #   url = "https://codeload.github.com/anthropics/skills/tar.gz/e4bb5d960d87126ff3b3a8af1a104b7db67560ba";
      #   extension = "tar.gz";
      #
      #   hash = "sha256-Gr9LatjawHHK9uKpoclWoiDHZ0NTpP3/4Pmeatl8p/Q=";
      # };
      # Realise the browser and SDK during the system build.
      android = (pkgs.androidenv.override { licenseAccepted = true; }).composeAndroidPackages {
        platformVersions = [ "35" ];
        buildToolsVersions = [ "35.0.0" ];
        includeEmulator = true;
        includeSystemImages = true;
        systemImageTypes = [ "google_apis" ];
        abiVersions = [ "x86_64" ];
        includeNDK = false;
        includeSources = false;
      };
      sdk = "${android.androidsdk}/libexec/android-sdk";
      devTools = [
        pkgs.chromium
        pkgs.chromedriver
        pkgs.xorg-server # Xvfb for pi-browser's default headed mode.
        pkgs.xauth
        pkgs.android-tools
        android.androidsdk
        pkgs.jdk17
        pkgs.gnutar
        pkgs.unzip
        pkgs.zip
        pkgs.gcc
        pkgs.pkg-config
        pkgs.typst
      ];
      androidAvd = pkgs.writeShellApplication {
        name = "pi-android-avd";
        runtimeInputs = [
          android.androidsdk
          pkgs.jdk17
        ];
        text = ''
          export ANDROID_HOME=${sdk}
          export ANDROID_SDK_ROOT=${sdk}
          export JAVA_HOME=${pkgs.jdk17}
          export ANDROID_USER_HOME="$HOME/.android"
          export ANDROID_AVD_HOME="$HOME/.android/avd"
          mkdir -p "$ANDROID_AVD_HOME"
          name="''${1:-pi-api35}"
          if [[ ! -f "$ANDROID_AVD_HOME/$name.ini" ]]; then
            ${android.androidsdk}/bin/avdmanager create avd \
              --name "$name" --package 'system-images;android-35;google_apis;x86_64' \
              --device pixel_6 <<< no
          fi
          echo "Created/available: $name"
          echo "Start: emulator -avd $name -no-window -no-audio -gpu swiftshader_indirect"
        '';
      };
      devCheck = pkgs.writeShellApplication {
        name = "pi-dev-check";
        runtimeInputs = cliTools ++ devTools;
        text = builtins.readFile ./dev-check.sh;
      };
    in
    {
      # The upstream module only declares Pi options and systemPackages, which
      # nix-darwin also supports. Drop flake-parts' NixOS class annotation.
      imports = [ (builtins.removeAttrs inputs.pi.nixosModules.default [ "_class" ]) ];

      # Current NixOS/systemd supplies Android USB uaccess rules automatically.
      # KVM still needs host group membership; jail mounts cannot grant it.
      users = lib.mkIf isLinux {
        users.abhi.extraGroups = [ "kvm" ];
      };
      environment.systemPackages = lib.mkIf (!isLinux) cliTools;
      programs.pi.coding-agent = {
        enable = true;

        themes = [ ./kanso.json ];
        extensions = [
          ./extensions/header.ts
          ./extensions/ask-question.ts
          # ./extensions/bash-guard
          ./extensions/prompt-snippets
        ];
        environment.SEARXNG_URL.value = "https://searxng.home.abhirath.net";
        rules = ''
          Nix is available. Prefer the project's dev shell (nix develop -c <command>), or use nix shell nixpkgs#<tool> -c <command> for missing one-off tools. Report sandbox restrictions if they block Nix.
          Inspect repo instructions and git status. Preserve user changes. Carry reversible work through implementation, verification, and recovery. Ask about material ambiguity or irreversible actions.
          Search with rg or rg --files. Use ast-grep for syntax-aware matches. Bound reads and command output. Delegate only when it saves work overall. Report results and checks briefly.
          ${lib.optionalString isLinux "For visual tests, check pi-dev-check and use the preinstalled browser/Android SDK."}
          For local app tests, use the project's browser runner with an installed browser. Keep web-tool network protections in place. Ask before using physical devices.
        '';
        settings = {
          defaultProvider = "openai-codex";
          defaultThinkingLevel = "medium";
          "observational-memory".model = {
            provider = "google";
            id = "gemini-3.8-flash";
            thinking = "low";
          };
          # The shell provides search and listing with no extra tool schemas.
          defaultTools = [
            "read"
            "bash"
            "edit"
            "write"
          ];
          skills = [
            # "${reactSkills}/skills/react-best-practices"
            # "${anthropicSkills}/skills/pdf"
            ./skills/asd-ste100
            "${inputs.impeccable}/.pi/skills/impeccable"
            "${inputs.impeccable}"

          ]
          ++ selectSkills "${inputs.matt-skills}" [
            "grill-me"
            "grilling"
            "domain-modeling"
            "grill-with-docs"
          ]
          ++ selectSkills "${inputs.tstack}/skills" [
            "file-pr"
            "babysit-pr"
            "leaving-pr-comments"
          ];
          packages = [
            "npm:@blazer2k/searxng-suite@0.2.3"
            # "npm:@tintinweb/pi-subagents@0.20.0"
            "npm:pi-subagents@0.9.0"
            "npm:@kvidzibo/pi-browser@0.1.0"
            "npm:pi-observational-memory@3.1.4"
            "npm:pi-ast-sgrep@2.7.0"
          ];
        };
        # ---------------------------------------------------------------------
        # Bubblewrap jail
        # ---------------------------------------------------------------------

        jail = lib.mkIf isLinux {
          enable = true;

          permissions =
            combinators: with combinators; [
              # Allow network access.
              #
              # Needed for normal agent usage, package registries, GitHub,
              # documentation, etc.
              network

              # The jail does not see the host's /etc/nix/nix.conf. Match its
              # experimental features without exposing the host configuration.
              (set-env "NIX_CONFIG" "experimental-features = nix-command flakes ca-derivations")

              # Make the directory from which `pi` is launched writable.
              #
              # This is what makes the git-workspace-per-agent design work:
              #
              #   cd ~/agents/oculog/auth
              #   pi
              #
              # Only that workspace becomes the working directory.
              mount-cwd

              # Display sockets are optional so headless/WSL sessions still work.
              # X11 access is powerful; prefer Xvfb for unattended browsing.
              (try-fwd-env "WAYLAND_DISPLAY")
              (try-fwd-env "XDG_RUNTIME_DIR")
              (try-fwd-env "XDG_SESSION_TYPE")
              (add-runtime ''
                if [[ -n "''${WAYLAND_DISPLAY:-}" && -n "''${XDG_RUNTIME_DIR:-}" ]]; then
                  display_path="$WAYLAND_DISPLAY"
                  [[ "$display_path" = /* ]] || display_path="$XDG_RUNTIME_DIR/$display_path"
                  RUNTIME_ARGS+=(--ro-bind-try "$display_path" "$display_path")
                fi
              '')
              (runtime-deep-ro-bind "/etc/fonts")
              (try-fwd-env "DISPLAY")
              (try-fwd-env "XAUTHORITY")
              (try-readwrite "/tmp/.X11-unix")
              (try-readonly (noescape "\"\${XAUTHORITY:-$HOME/.Xauthority}\""))

              # Android needs device mounts, not ordinary file binds. Optional
              # on WSL/headless machines; host udev/group permissions still apply.
              (unsafe-add-raw-args "--dev-bind-try /dev/kvm /dev/kvm")
              (unsafe-add-raw-args "--dev-bind-try /dev/bus/usb /dev/bus/usb")
              (try-readonly "/sys/bus/usb")
              (try-readonly "/sys/devices")

              # Persist only development state, not the entire real home.
              (add-runtime ''
                mkdir -p ~/.android/avd ~/.cache/pi-dev ~/.cache/pnpm ~/.local/share/pnpm ~/.gradle
              '')
              (readwrite (noescape "~/.android"))
              (readwrite (noescape "~/.cache/pi-dev"))
              (readwrite (noescape "~/.cache/pnpm"))
              (readwrite (noescape "~/.local/share/pnpm"))
              (readwrite (noescape "~/.gradle"))
              (set-env "XDG_CACHE_HOME" (noescape "\"$HOME/.cache/pi-dev\""))
              (set-env "PNPM_HOME" (noescape "\"$HOME/.local/share/pnpm\""))
              (set-env "ANDROID_HOME" sdk)
              (set-env "ANDROID_SDK_ROOT" sdk)
              (set-env "ANDROID_USER_HOME" (noescape "\"$HOME/.android\""))
              (set-env "ANDROID_AVD_HOME" (noescape "\"$HOME/.android/avd\""))
              (set-env "JAVA_HOME" "${pkgs.jdk17}")
              (set-env "PI_BROWSER_EXECUTABLE" "${pkgs.chromium}/bin/chromium")
              (set-env "PUPPETEER_EXECUTABLE_PATH" "${pkgs.chromium}/bin/chromium")
              (set-env "PUPPETEER_SKIP_DOWNLOAD" "true")
              (set-env "PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD" "1")

              # Explicitly expose development tools.
              #
              # add-pkg-deps includes the package runtime closure and adds
              # its bin/ directory to PATH inside the jail.
              (add-pkg-deps (
                cliTools
                ++ devTools
                ++ [
                  androidAvd
                  devCheck
                ]
                ++ [
                  pkgs.coreutils
                  pkgs.findutils
                  pkgs.diffutils
                  pkgs.gnugrep
                  pkgs.gnused
                  pkgs.gawk

                  pkgs.nix
                  pkgs.bash
                ]
              ))

              # Useful so git/git know your identity and preferences.
              #
              # Read-only: Pi cannot modify the host configuration.
              (try-readonly (noescape "~/.gitconfig"))
            ];
        };
      };
    };
in
{
  flake.nixosModules.pi = piModule;
  flake.darwinModules.pi = piModule;
}
