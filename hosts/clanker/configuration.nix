{ config, pkgs, custom, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "clanker";

  # EFI boot loader
  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
    useOSProber = true;
  };

  console.keyMap = "uk";
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  # NVIDIA GTX 1660 Super — Turing (TU116)
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      vaapiVdpau
      libvdpau-va-gl
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  users.users.${custom.username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" "networkmanager" ];
  };

  # XRDP for remote desktop
  services.xrdp = {
    enable = true;
    defaultWindowManager = "startplasma-x11";
    ip = "10.0.0.199";
  };

  # Tailscale
  services.tailscale.enable = true;

  # Firewall — XRDP
  networking.firewall.allowedTCPPorts = [
    3389  # XRDP
    3350  # xrdp sesman
  ];
}
