# User-level config (Home Manager): niri settings, DMS, kitty, vicinae.
{ inputs, pkgs, config, ... }:
{
  imports = [
    inputs.niri.homeModules.niri
    inputs.dms.homeModules.dank-material-shell
    inputs.dms.homeModules.niri
    inputs.vicinae.homeManagerModules.default
  ];

  home.username = "shaz"; # <- your username
  home.homeDirectory = "/home/shaz";
  home.stateVersion = "27.05"; # don't change after first switch
  # Make micro the default editor (git commits, sudoedit, etc.)
  home.sessionVariables = {
    EDITOR = "micro";
    VISUAL = "micro";
  };
  home.packages = with pkgs; [
    xwayland-satellite # X11 apps / Steam
    wl-clipboard
    playerctl
    claude-code
    opencode
  ];

  gtk.enable = true;
  gtk.iconTheme = {
    package = pkgs.gruvbox-plus-icons;
    name = "Gruvbox-Plus-Dark";
  };
  qt.enable = true;
  
# --- home manager modules --------------------------------------------------
  programs.firefox.enable = true;

  # --- zsh + starship prompt (themed by Stylix) ------------------------------
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history.size = 10000;

    shellAliases = {
      rebuild = "cd ~/projects/nixos && git add -A && sudo nixos-rebuild switch --flake .#nixos; cd -";
      update  = "cd ~/projects/nixos && nix flake update && git add -A && sudo nixos-rebuild switch --flake .#nixos; cd -";
    };
    
    initContent = ''
    bindkey '^H'      backward-kill-word   # Ctrl+Backspace: delete previous word
    bindkey '^[[3;5~' kill-word            # Ctrl+Delete: delete next word
    bindkey '^[[1;5D' backward-word        # Ctrl+Left: jump one word left
    bindkey '^[[1;5C' forward-word         # Ctrl+Right: jump one word right
    bindkey '^[[H'    beginning-of-line    # Home
    bindkey '^[[F'    end-of-line          # End
    bindkey '^[[3~'   delete-char          # Delete

    # Stop at / . - _ so Ctrl+Backspace deletes one path part, not the whole path
    WORDCHARS=''${WORDCHARS//[\/.\-_]/}
    '';

  };
  programs.starship.enable = true;

  programs.kitty = {
    enable = true;
    settings = {
      window_padding_width = 12;
      hide_window_decorations = "titlebar-only";
      remember_window_size = false;
      copy_on_select ="clipboard";
      strip_trailing_spaces = "smart";
    };
    extraConfig =''
      mouse_map right press ungrabbed paste_from_clipboard
    '';
  };

  # --- Launcher ---------------------------------------------------------------
  programs.vicinae = {
    enable = true;
    systemd = {
      enable = true;
      autoStart = true;
      environment.USE_LAYER_SHELL = 1;
    };
    settings.font.size = 11;
  };

  # --- DankMaterialShell ------------------------------------------------------
  programs.dank-material-shell = {
    enable = true;
    enableSystemMonitoring = true;
    enableCalendarEvents = false;
    enableDynamicTheming = false; # Stylix themes it instead
    enableVPN = false;
    enableClipboardPaste = false;

    systemd = {
      enable = true;
      restartIfChanged = true;
    };

    niri.includes = {
      enable = true;
      override = false; # our niri settings below win
    };

    settings = {
      # Colours and fonts come from Stylix automatically (its DMS target)
      widgetOutlineEnabled = true;
    };

    # Put any image here (one of your own photos works great)
    session.wallpaperPath = "${config.home.homeDirectory}/Pictures/wallpaper.jpg";

    clipboardSettings.disabled = true;
  };

  # --- niri ---------------------------------------------------------------------
  programs.niri = {
    enable = true;
    package = pkgs.niri;

    settings = {
      prefer-no-csd = true;
      hotkey-overlay.skip-at-startup = true;
      screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";

      input.keyboard.xkb.layout = "fr";

      # Ultrawide: get the real name/mode with `niri msg outputs`, then uncomment
      outputs."HDMI-A-1" = {
        mode = {
          width = 3440;
          height = 1440;
          refresh = 239.989;
        };
        scale = 1.25;
      };

      cursor = {
      	theme = "phinger-cursors-dark";
      	size = 32;
      };
      
      layout = {
        gaps = 16;
        center-focused-column = "on-overflow";
        background-color = "transparent";
        preset-column-widths = [
          { proportion = 1.0 / 3.0; }
          { proportion = 1.0 / 2.0; }
          { proportion = 2.0 / 3.0; }
        ];
        default-column-width.proportion = 0.5;
        focus-ring = {
          enable = true;
          active.color = "#7C6F64";
        };
        shadow.enable = false;
      };

      window-rules = [
        {
          geometry-corner-radius = {
            top-left = 12.0;
            top-right = 12.0;
            bottom-left = 12.0;
            bottom-right = 12.0;
          };
          clip-to-geometry = true;
        }
        {
          matches = [ { title = "^[Pp]icture[- ]in[- ][Pp]icture$"; } ];
          open-floating = true;
        }
      ];

      binds = {
        "Mod+Shift+Slash".action.show-hotkey-overlay = [ ];
        "Mod+Return".action.spawn = "kitty";
        "Mod+Space".action.spawn = [ "vicinae" "toggle" ];
        "Mod+Q".action.close-window = [ ];
        "Mod+O".action.toggle-overview = [ ];

        "XF86AudioRaiseVolume" = { allow-when-locked = true; action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1"; };
        "XF86AudioLowerVolume" = { allow-when-locked = true; action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-"; };
        "XF86AudioMute" = { allow-when-locked = true; action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; };
        "XF86AudioPlay" = { allow-when-locked = true; action.spawn-sh = "playerctl play-pause"; };
        "XF86AudioNext" = { allow-when-locked = true; action.spawn-sh = "playerctl next"; };
        "XF86AudioPrev" = { allow-when-locked = true; action.spawn-sh = "playerctl previous"; };

        # Focus / move (vim keys)
        "Mod+H".action.focus-column-left = [ ];
        "Mod+J".action.focus-window-down = [ ];
        "Mod+K".action.focus-window-up = [ ];
        "Mod+L".action.focus-column-right = [ ];
        "Mod+Ctrl+H".action.move-column-left = [ ];
        "Mod+Ctrl+J".action.move-window-down = [ ];
        "Mod+Ctrl+K".action.move-window-up = [ ];
        "Mod+Ctrl+L".action.move-column-right = [ ];

        # Workspaces
        "Mod+U".action.focus-workspace-down = [ ];
        "Mod+I".action.focus-workspace-up = [ ];
        "Mod+Ctrl+U".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+I".action.move-column-to-workspace-up = [ ];
        "Mod+1".action.focus-workspace = 1;
        "Mod+2".action.focus-workspace = 2;
        "Mod+3".action.focus-workspace = 3;
        "Mod+4".action.focus-workspace = 4;
        "Mod+5".action.focus-workspace = 5;
        "Mod+Ctrl+1".action.move-column-to-workspace = 1;
        "Mod+Ctrl+2".action.move-column-to-workspace = 2;
        "Mod+Ctrl+3".action.move-column-to-workspace = 3;
        "Mod+Ctrl+4".action.move-column-to-workspace = 4;
        "Mod+Ctrl+5".action.move-column-to-workspace = 5;

        # Columns & sizing
        "Mod+BracketLeft".action.consume-or-expel-window-left = [ ];
        "Mod+BracketRight".action.consume-or-expel-window-right = [ ];
        "Mod+R".action.switch-preset-column-width = [ ];
        "Mod+F".action.maximize-column = [ ];
        "Mod+Shift+F".action.fullscreen-window = [ ];
        "Mod+C".action.center-column = [ ];
        "Mod+Minus".action.set-column-width = "-10%";
        "Mod+Equal".action.set-column-width = "+10%";
        "Mod+V".action.toggle-window-floating = [ ];
        "Mod+W".action.toggle-column-tabbed-display = [ ];

        # Screenshots
        "Print".action.screenshot = [ ];
        "Ctrl+Print".action.screenshot-screen = [ ];
        "Alt+Print".action.screenshot-window = [ ];

        "Mod+Shift+E".action.quit = [ ];
      };
    };
  };

  programs.micro = {
    enable = true;
    settings = {
      colorscheme = "simple";   # follows your terminal's Gruvbox colours
      tabsize = 2;
      mkparents = true;         # create missing folders when saving
    };
  };
}
