# System-level desktop: niri, login screen, theme, fonts, shell.
{ inputs, pkgs, config, ... }:
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    inputs.niri.overlays.niri
    inputs.vicinae.overlays.default
  ];

  # --- niri -----------------------------------------------------------------
  programs.niri.enable = true;

  xdg.portal = {
    enable = true;
    config.common.default = [ "gnome" ];
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
  };

  # --- Login: tuigreet -> niri ----------------------------------------------
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
      user = "greeter";
    };
  };

  # --- Things DMS uses (battery/power info, user avatar, etc.) ---------------
  services.upower.enable = true;
  services.accounts-daemon.enable = true;

  # --- Sound ----------------------------------------------------------------
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # --- Theme: Gruvbox Material, JetBrains Mono everywhere --------------------
  stylix = {
    enable = true;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-material-dark-medium.yaml";

    cursor = {
      package = pkgs.phinger-cursors;
      name = "phinger-cursors-dark";
      size = 32;
    };

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font Mono";
      };
      sansSerif = config.stylix.fonts.monospace;
      serif = config.stylix.fonts.monospace;
      sizes = {
        terminal = 10;
        desktop = 10;
        applications = 10;
      };
    };
  };

  # --- Shell (zsh) -----------------------------------------------------------
  programs.zsh.enable = true;
  users.users.shaz.shell = pkgs.zsh; # <- your username

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
