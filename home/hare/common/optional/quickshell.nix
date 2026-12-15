{
  config,
  pkgs,
  ...
}: let
  link = config.lib.file.mkOutOfStoreSymlink;
  colors = ''
    pragma Singleton
    import Quickshell
    import QtQuick

    Singleton {
        property color bg: "#${config.lib.stylix.colors.base00}"
        property color bgAlt: "#${config.lib.stylix.colors.base01}"
        property color bgDarker: "#${config.lib.stylix.colors.base01}"
        property color border: "#${config.lib.stylix.colors.base02}"
        property color separator: "#${config.lib.stylix.colors.base03}"
        property color mutedText: "#${config.lib.stylix.colors.base03}"
        property color fg: "#${config.lib.stylix.colors.base05}"
        property color accent: "#${config.lib.stylix.colors.base0B}"
        property color accentDarker: "#69847A"
        property color accent2: "#${config.lib.stylix.colors.base0C}"
        property color accent2Darker: "#C89726"

        property color backgroundColor: "#282828"
        property color foregroundColor: "#${config.lib.stylix.colors.base05}"
        property color indicatorBGColor: "#5C746A"
        property color borderColor: "#282828"
        property color moduleBG: "#2A2A2A"
        property color accent2Color: "#83A598"
        property color gradientAccent2Color: "#83A598"  //bottom / right of volume bar
        property color errorColor: "#9A4235"
        property color shadowColor: "#CC784d37"  // this applies to the dashboard shadow as well. you can disable shadow from config

        // property color panelTop: "#a0a8a8"
        property color panelTop: "#${config.lib.stylix.colors.base03}" // Gruvbox base03
        // property color panelColor: "#8b9494"
        property color panelColor: "#${config.lib.stylix.colors.base02}" // Gruvbox base02
        // property color panelBottom: "#7b8585"
        property color panelBottom: "#${config.lib.stylix.colors.base01}" // Gruvbox base01
        // property color panelLight: "#d8dddd"
        property color panelLight: "#${config.lib.stylix.colors.base05}" // Gruvbox base05
        // property color panelShadow: "#3e4646"
        property color panelShadow: "#${config.lib.stylix.colors.base03}" // Gruvbox base03
        // property color panelDark: "#5e6868"
        property color panelDark: "#${config.lib.stylix.colors.base01}" // Gruvbox base01
        // property color panelRecess: "#6f7979"
        // Tint halfway between base01 (panelBottom) and base02 (panelColor).
        property color panelRecess: Qt.rgba(
            (panelBottom.r + panelColor.r) / 2,
            (panelBottom.g + panelColor.g) / 2,
            (panelBottom.b + panelColor.b) / 2,
            1
        )
        // property color innerBorderColor: "#6f7979"
        property color innerBorderColor: "#${config.lib.stylix.colors.base03}" // Gruvbox base03
        // property color textColor: "#111616"
        property color textColor: "#${config.lib.stylix.colors.base06}" // Gruvbox base06
        // property color matchColor: "#c96a4c"
        property color matchColor: "#${config.lib.stylix.colors.base08}" // Gruvbox base08
        // property color accentColor: "#78baba"
        property color accentColor: "#${config.lib.stylix.colors.base0D}" // Gruvbox base0D
        // property color logoColor: "#111616"
        property color logoColor: "#${config.lib.stylix.colors.base06}" // Gruvbox base06

        // property color clockBackground: "#202c2c"
        property color clockBackground: "#${config.lib.stylix.colors.base00}" // Gruvbox base0D
        // property color tickColor: "#eef2f2"
        property color tickColor: "#${config.lib.stylix.colors.base07}" // Gruvbox base07
        // property color hourHandColor: "#f4f6f6"
        property color hourHandColor: "#${config.lib.stylix.colors.base06}" // Gruvbox base06
        // property color minuteHandColor: "#f4f6f6"
        property color minuteHandColor: "#${config.lib.stylix.colors.base06}" // Gruvbox base06
        // property color secondHandColor: "#c96a4c"
        property color secondHandColor: "#${config.lib.stylix.colors.base08}" // Gruvbox base08
    }
  '';
  font = ''
    pragma Singleton
    import QtQuick
    import Quickshell

    Singleton {
        // Global font settings. All sizes below are point sizes (pt), not pixels.
        property string family: "${config.stylix.fonts.monospace.name}"

        // These values preserve the previous pixel-based appearance at 96 DPI
        // (px * 0.75). Change any token directly to use a different point size,
        // for example: body: 12 or heading: 16.
        property real tiny: 12
        property real small: 12
        property real body: 12
        property real label: 12
        property real heading: 12
        property real workspace: 12

        // qs-awesome bar text sizes. These preserve the old pixel sizes at
        // 96 DPI (16px = 12pt, 20px = 15pt, 14px = 10.5pt).
        property real bar: 12
        property real barIcon: 12
        property real barSmall: 12
    }
  '';
  # property real tiny: 6
  # property real small: 6.75
  # property real body: 7.5
  # property real label: 8.25
  # property real heading: 9
  # property real workspace: 10.5

  # Notification history is state that should survive reboots, so it lives in
  # XDG_STATE_HOME rather than XDG_CACHE_HOME (which cleanup tools may wipe).
  # It is encrypted with systemd-creds in user scope: AES-256-GCM bound to
  # this machine/user, with no encryption key stored next to the data.
  notificationHistoryStore = pkgs.writeShellApplication {
    name = "qs-notification-history";
    text = ''
      state_root="$XDG_STATE_HOME"
      if [ -z "$state_root" ]; then
        state_root="$HOME/.local/state"
      fi

      state_dir="$state_root/qs-awesome"
      file="$state_dir/notification-history.cred"
      cred_name="qs-awesome-notifications"

      creds="$(command -v systemd-creds || true)"
      if [ -z "$creds" ] && [ -x /run/current-system/sw/bin/systemd-creds ]; then
        creds=/run/current-system/sw/bin/systemd-creds
      fi
      if [ -z "$creds" ]; then
        echo "qs-notification-history: systemd-creds is not available" >&2
        exit 1
      fi

      umask 077

      case "$1" in
        load)
          if [ ! -f "$file" ]; then
            printf '[]'
            exit 0
          fi
          exec "$creds" decrypt --user --name="$cred_name" "$file" -
          ;;
        save)
          mkdir -p "$state_dir"
          chmod 700 "$state_dir"
          tmp="$(mktemp "$state_dir/.notification-history.XXXXXX")"
          trap 'rm -f "$tmp"' EXIT
          "$creds" encrypt --user --name="$cred_name" - "$tmp"
          chmod 600 "$tmp"
          mv -f "$tmp" "$file"
          trap - EXIT
          ;;
        clear)
          rm -f "$file"
          ;;
        *)
          echo "usage: qs-notification-history load|save|clear" >&2
          exit 2
          ;;
      esac
    '';
  };
  configQml = ''
    pragma Singleton
    import Quickshell
    import qs.shared

    Singleton {
        property string fontMono: "${config.stylix.fonts.monospace.name}"
        property string fontSansSerif: "${config.stylix.fonts.sansSerif.name}"
        property string fontIcon: "NotoSans Nerd Font Propo"
        property real fontSize: ${toString config.stylix.fonts.sizes.terminal}
        property string notificationHistoryStore: "${notificationHistoryStore}/bin/qs-notification-history"
    }
  '';
in {
  programs.quickshell = {
    enable = true;
    systemd.enable = false;
  };

  xdg.configFile = {
    "quickshell".source = pkgs.runCommand "qs-config" {} ''
      set -euo pipefail
      mkdir -p $out/shared

      cp -r ${./quickshell}/. $out/

      cat > $out/shared/Colors.qml <<EOF
      ${colors}
      EOF
      cat > $out/shared/Typography.qml <<EOF
      ${font}
      EOF
      cat > $out/shared/Config.qml <<EOF
      ${configQml}
      EOF
    '';

    "qs-dwm".source = pkgs.runCommand "qs-config" {} ''
      set -euo pipefail
      mkdir -p $out/shared

      cp -r ${./qs-dwm}/. $out/

      cat > $out/shared/Colors.qml <<EOF
      ${colors}
      EOF
      cat > $out/shared/Typography.qml <<EOF
      ${font}
      EOF
      cat > $out/shared/Config.qml <<EOF
      ${configQml}
      EOF
    '';

    "qs-awesome".source = pkgs.runCommand "qs-config" {} ''
      set -euo pipefail
      mkdir -p $out/shared

      cp -r ${./qs-awesome}/. $out/

      cat > $out/shared/Colors.qml <<EOF
      ${colors}
      EOF
      cat > $out/shared/Config.qml <<EOF
      ${configQml}
      EOF
    '';

    "qs-nscde".source = pkgs.runCommand "qs-config" {} ''
      set -euo pipefail
      mkdir -p $out/shared

      cp -r ${./qs-nscde}/. $out/

      cat > $out/shared/Colors.qml <<EOF
      ${colors}
      EOF
      cat > $out/shared/Typography.qml <<EOF
      ${font}
      EOF
      cat > $out/shared/Config.qml <<EOF
      ${configQml}
      EOF
    '';

    "qs-nscde-flat".source = pkgs.runCommand "qs-config-flat" {} ''
      set -euo pipefail
      mkdir -p $out/shared

      cp -r ${./qs-nscde-flat}/. $out/

      cat > $out/shared/Colors.qml <<EOF
      ${colors}
      EOF
      cat > $out/shared/Typography.qml <<EOF
      ${font}
      EOF
      cat > $out/shared/Config.qml <<EOF
      ${configQml}
      EOF
    '';

    "qs-sway".source = ./qs-sway;
    "qs-hyprland".source = ./qs-hyprland;
  };
}
