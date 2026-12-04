{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Development / editors
    docker
    fd
    gh
    git
    ripgrep
    vscode
    neovim

    # Terminal / shell / utilities
    fastfetch
    fetch
    kitty
    unzip
    wget

    # Sway / Wayland / desktop
    grim
    brightnessctl
    wofi
    jq
    ffmpeg
    amberol
    loupe
    showtime
    slurp
    swappy
    wl-clipboard
    btop
    swaybg
    swaylock

    # Desktop / files / storage
    desktop-file-utils
    glib
    gvfs
    prismlauncher
    rpi-imager
    kdePackages.dolphin
    tumbler
    udiskie
    filezilla
    pipewire

    # Audio / graphics
    mesa-demos
    pavucontrol
    playerctl
    qt6.qtmultimedia
    vlc

    # Browsers / communication
    discord
    firefox

    # Authentication / system security
    polkit_gnome
  ];


  programs.xfconf.enable = true;

  fonts = {
    fontconfig.enable = true;

    packages = with pkgs; [
      nerd-fonts.caskaydia-cove
    ];
  };


  environment.etc."xdg/applications/overskride.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Overskride
    Comment=Bluetooth manager
    Exec=overskride
    Icon=overskride
    Terminal=false
    Categories=GTK;Settings;HardwareSettings;
  '';
}
