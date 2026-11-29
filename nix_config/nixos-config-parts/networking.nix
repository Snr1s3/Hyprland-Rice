{ hostName, ... }:

{
	networking = {
        hostName = hostName;

        networkmanager.enable = true;
        wireless.enable = true;
    };
    networking.firewall.allowedTCPPorts = [ 25565 ];
}