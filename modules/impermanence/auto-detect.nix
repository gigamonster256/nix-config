{
  persistence.programs = {
    nixos = {
      bluetooth = {
        namespace = "hardware";
        directories = [ "/var/lib/bluetooth" ];
      };
      fprintd = {
        namespace = "services";
        directories = [ "/var/lib/fprint" ];
      };
    };

    nixos-home = {
      zoom-us = {
        directories = [ ".zoom" ];
        files = [
          ".config/zoom.conf"
          ".config/zoomus.conf"
        ];
      };
      alvr = {
        directories = [
          ".config/alvr"
          ".config/openvr"
        ];
      };
      librepods = {
        # bluetooth pairing keys for the connected AirPods
        directories = [ ".config/AirPodsTrayApp" ];
      };
    };
  };
}
