{config, pkgs, lib, ...}: let
  inherit (lib) mkEnableOption mkIf;
  config' = config.meow.interface;
in {
  options = {
    meow.interface = {
      printers.enable = mkEnableOption "enable printer services and default printer";
    };
  };

  config = mkIf config'.printers.enable {
    services.printing = {
      enable = true;
      drivers = [ pkgs.hplip ];
    };

    hardware.printers = {
      ensurePrinters = [
        {
          name = "the";
          location = "home";
          deviceUri = "hp:/net/Smart_Tank_7000_series?ip=192.168.1.173";
          model = "HP/hp-smart_tank_7000_series.ppd.gz";
        }
      ];
      ensureDefaultPrinter = "the";
    };
  };
}
