{pkgs, ...}: {
  system.stateVersion = "26.11";
  nixpkgs.hostPlatform = "aarch64-linux";
  home-manager.sharedModules = [{home.stateVersion = "26.11";}];

  meow = {
    desktop = {
      enable = true;
      discord.enable = true;
      alacritty.fontSize = 10.5;
      niri = {
        enable = true;
        monitor = "eDP-1";
        scale = 1.65;
      };
    };

    interface = {
      wifi.enable = true; # useless
      bluetooth.enable = true; # useful
      printers.enable = true;
    };
  };

  networking = {
    hostName = "beantop";
    networkmanager.wifi.backend = "iwd";
  };

  services.better-touchbar.enable = true;

  hardware.asahi = {
    enable = true;
    # the peripheral firmware is "non-free [and] non-redistributable," so
    # i can't put it in my flake. thankfully, nix is awesome and has
    # requireFile :3. thanks apple /s
    peripheralFirmwareDirectory = pkgs.requireFile {
      name = "vendorfw";
      hashMode = "recursive";
      hash = "sha256-pEdOOcL+/FrQioxovcbjjLCK0P1nTQXUFaRT/VdROuI="; # haha it says fart
      message = "nix-store --add-fixed sha256 --recursive /boot/vendorfw\nnix hash path --algo sha256 /boot/vendorfw";
    };
  };

  boot = {
    initrd.availableKernelModules = ["usb_storage"];

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = false; # no!!!
    };
  };

  /*fileSystems."/" = {
    device = "/dev/disk/by-uuid/3219009f-2bed-43d7-a68a-5ed6109418d5";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/45BD-13F7";
    fsType = "vfat";
    options = ["fmask=0022" "dmask=0022"];
  };*/
  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/de730754-9756-498f-8bf6-74f7ae6dbbdf";
      fsType = "btrfs";
      options = [ "subvol=root" "compress=zstd" ];
    };
    "/home" = {
      device = "/dev/disk/by-uuid/de730754-9756-498f-8bf6-74f7ae6dbbdf";
      fsType = "btrfs";
      options = [ "subvol=home" "compress=zstd" ];
    };
    "/nix" = {
      device = "/dev/disk/by-uuid/de730754-9756-498f-8bf6-74f7ae6dbbdf";
      fsType = "btrfs";
      options = [ "subvol=nix" "compress=zstd" "noatime" ];
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/BBBC-1411";
      fsType = "vfat";
    };
  };
}
