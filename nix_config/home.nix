{ config, hostName, pkgs, userName, ... }:

{
  # ============================================================================
  # Home Manager
  # ============================================================================

  home = {
    username = userName;
    homeDirectory = "/home/${userName}";
    stateVersion = "26.05";
  };

  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];

  xdg.configFile = {
    "fastfetch".source = ./app-configs/fastfetch;
    "hypr".source = ./app-configs/hypr;
    "wofi".source = ./app-configs/wofi;
    "kitty".source = ./app-configs/kitty;
    "quickshell".source = ./app-configs/quickshell;
    "mango".source = ./app-configs/mango;
    "sway".source = ./app-configs/sway;
    "swaylock/config".source = ./app-configs/swaylock/config;
  };

  # ============================================================================
  # GTK / Appearance
  # ============================================================================
  gtk = {
    enable = true;

    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };

    iconTheme = {
      name = "Papirus";
      package = pkgs.papirus-icon-theme;
    };

    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
  };
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };

  };

  xdg.configFile."gtk-3.0/settings.ini".force = true;
  xdg.configFile."gtk-4.0/settings.ini".force = true;

  # ============================================================================
  # Bash
  # ============================================================================
  programs.bash = {
    enable = true;

    shellAliases = {
      bondia = "echo Bon Dia Alba";
      scan_apps = "update-desktop-database ~/.local/share/applications";
      reload_mango = "mmsg dispatch reload_config";
      rice-rebuild = "sudo nixos-rebuild switch --flake /home/alba/github/Hyprland-Rice/nix_config#BonDia --upgrade";
    };

    initExtra = ''
      __git_branch() {
        local branch
        branch=$(git branch --show-current 2>/dev/null)

        [[ -n "$branch" ]] && printf " (%s)" "$branch"
      }

      shopt -s promptvars

      PS1='\[\e[38;2;249;226;175m\](\[\e[38;2;137;180;250m\]\A\[\e[38;2;249;226;175m\])-(\[\e[38;2;203;166;247m\]\h\[\e[38;2;249;226;175m\])-(\[\e[38;2;166;227;161m\]\W\[\e[38;2;249;226;175m\])$(\_\_git\_branch)\[\e[38;2;249;226;175m\]:\[\e[0m\] '
    '';
  };
}
