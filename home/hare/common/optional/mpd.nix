{ pkgs, config, ... }:
{
  services = {
    mpd = {
      enable = true;
      extraConfig = ''
        audio_output {
          type "pipewire"
          name "MPD Output"
        }
      '';

      # network.listenAddress = "any"; # if you want to allow non-localhost connections
      musicDirectory = "${config.xdg.userDirs.music}";
    };
    mpd-discord-rpc.enable = false;
    mpd-mpris = {
      enable = true;
      # mpd.useLocal = true;
    };
  };

  home.packages = with pkgs; [
    mpc
    # euphonica
    # ymuse
    ncmpcpp
    # cantata
    # rmpc
  ];
}
