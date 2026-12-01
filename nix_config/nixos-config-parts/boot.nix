{ ... }:

{
  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    maxGenerations = 5;

    style = {
      wallpapers = [
        ../app-configs/sway/wallpapers/w3.jpg
      ];
      wallpaperStyle = "stretched";

      interface = {
        branding = "NixOS";
      };

      graphicalTerminal = {
        font.scale = "1x1";

        # remove the soft gradient edge around the terminal
        marginGradient = 0;
            };
    };
  };

  boot.loader.efi.canTouchEfiVariables = true;
}