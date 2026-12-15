{pkgs, ...}: {
  home.packages = [
    pkgs.i3bar-river
  ];
  programs.i3status-rust = {
    enable = true;
    bars = {
      bottom = {
        blocks = [
          {
            block = "disk_space";
            path = "/";
            info_type = "available";
            interval = 60;
            warning = 20.0;
            alert = 10.0;
          }
          {
            block = "memory";
            format = " $icon $mem_total_used_percents.eng(w:2) ";
            format_alt = " $icon $swap_used_percents.eng(w:2) ";
          }
          {
            block = "cpu";
            interval = 1;
          }
          {
            block = "load";
            interval = 1;
            format = " $icon $1m ";
          }
          {block = "sound";}
          {
            block = "custom";
            command = "weather --plain=1";
            interval = 300;
          }
          {
            block = "custom";
            command = "namaz --waybar";
            interval = 60;
          }
          {
            block = "time";
            interval = 60;
            format = " $timestamp.datetime(f:'%a %d/%m %R') ";
          }
        ];
        settings = {
          theme = {
            theme = "plain";
            # overrides = {
            #   idle_bg = "#123456";
            #   idle_fg = "#abcdef";
            # };
          };
        };
        # icons = "awesome5";
        theme = "gruvbox-dark";
      };
    };
  };
}
