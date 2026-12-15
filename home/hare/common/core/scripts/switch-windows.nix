{
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    (writers.writeDashBin "switch-windows" ''
      # switch-windows - jump to any open window, from any workspace, using dmenu.
      #
      # Auto-detects the running window manager / compositor:
      #   Hyprland   (hyprctl)
      #   niri       (niri msg)
      #   sway / i3  (swaymsg / i3-msg)
      #   X11 EWMH   (wmctrl: awesome, dwm, xmonad, openbox, xfce, ...)
      #
      # Environment variables:
      #   SWITCH_WINDOWS_DMENU       dmenu command            (default: dmenu)
      #   SWITCH_WINDOWS_DMENU_ARGS  additional dmenu flags   (default: -i -l 20)
      #   SWITCH_WINDOWS_PROMPT      dmenu prompt             (default: Window: )

      dmenu_cmd=$SWITCH_WINDOWS_DMENU
      [ -n "$dmenu_cmd" ] || dmenu_cmd=dmenu

      dmenu_args=$SWITCH_WINDOWS_DMENU_ARGS
      [ -n "$dmenu_args" ] || dmenu_args='-i -l 20'

      dmenu_prompt=$SWITCH_WINDOWS_PROMPT
      [ -n "$dmenu_prompt" ] || dmenu_prompt='Window: '

      have() {
          command -v "$1" >/dev/null 2>&1
      }

      list_hyprland() {
          hyprctl clients -j | jq -r '
              def clean: (if . == null then "" else tostring end) | gsub("[\n\r\t]"; " ");
              [.[] | select(.mapped != false)]
              | sort_by((.workspace.id // 0), (.class // ""), (.title // ""))
              | .[]
              | "\(.address)\t[\((.workspace.name // "?") | clean)] \((.class // .initialClass // "?") | clean): \((.title // "") | clean)"
          '
      }

      list_niri() {
          niri msg --json windows | jq -r '
              def clean: (if . == null then "" else tostring end) | gsub("[\n\r\t]"; " ");
              sort_by((.workspace_id // 0), (.app_id // ""), (.title // ""))
              | .[]
              | "\(.id)\t[\((.workspace_id // "?") | clean)] \((.app_id // "?") | clean): \((.title // "") | clean)"
          '
      }

      list_sway() {
          "$1" -t get_tree | jq -r '
              def clean: (if . == null then "" else tostring end) | gsub("[\n\r\t]"; " ");
              [.. | objects
                  | select(.type? == "con" or .type? == "floating_con")
                  | select((.app_id? != null) or (.window_properties? != null))
              ]
              | sort_by((.app_id // .window_properties.class // ""), (.name // ""))
              | .[]
              | "\(.id)\t\((.app_id // .window_properties.class // "?") | clean): \((.name // .window_properties.title // "") | clean)"
          '
      }

      list_x11() {
          wmctrl -l | awk '
              NF >= 4 {
                  id = $1
                  title = $0
                  sub(/^[^ \t]+[ \t]+[^ \t]+[ \t]+[^ \t]+[ \t]+/, "", title)
                  gsub(/[\t\r\n]/, " ", title)
                  printf "%s\t%s\n", id, title
              }
          '
      }

      backend=
      if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && have hyprctl; then
          backend=hyprland
      elif [ -n "$NIRI_SOCKET" ] && have niri; then
          backend=niri
      elif [ -n "$SWAYSOCK" ] && have swaymsg; then
          backend=sway
      elif [ -n "$I3SOCK" ] && have i3-msg; then
          backend=i3
      elif [ -n "$DISPLAY" ] && have wmctrl; then
          backend=x11
      elif have hyprctl && hyprctl version >/dev/null 2>&1; then
          backend=hyprland
      elif have niri && niri msg version >/dev/null 2>&1; then
          backend=niri
      elif have swaymsg; then
          backend=sway
      elif have i3-msg; then
          backend=i3
      elif have wmctrl; then
          backend=x11
      else
          printf '%s\n' 'switch-windows: no supported window manager found' >&2
          exit 1
      fi

      case $backend in
          hyprland) windows=$(list_hyprland) ;;
          niri)     windows=$(list_niri) ;;
          sway)     windows=$(list_sway swaymsg) ;;
          i3)       windows=$(list_sway i3-msg) ;;
          x11)      windows=$(list_x11) ;;
      esac

      [ -n "$windows" ] || exit 0

      if ! have "$dmenu_cmd"; then
          printf 'switch-windows: dmenu command not found: %s\n' "$dmenu_cmd" >&2
          exit 1
      fi

      # Deliberately unquoted so SWITCH_WINDOWS_DMENU_ARGS may contain flags.
      # shellcheck disable=SC2086
      if ! selection=$(printf '%s\n' "$windows" | $dmenu_cmd $dmenu_args -p "$dmenu_prompt"); then
          exit 0
      fi

      [ -n "$selection" ] || exit 0
      id=$(printf '%s\n' "$selection" | cut -f1)
      [ -n "$id" ] || exit 0

      case $backend in
          hyprland)
              # Hyprland 0.5x+ uses the Lua dispatcher syntax; older versions use
              # the classic focuswindow dispatcher.
              if ! hyprctl dispatch "hl.dsp.focus({ window = \"address:$id\" })" >/dev/null 2>&1; then
                  hyprctl dispatch focuswindow "address:$id" >/dev/null || exit 1
              fi
              ;;
          niri)     niri msg action focus-window --id "$id" >/dev/null || exit 1 ;;
          sway)     swaymsg "[con_id=$id] focus" >/dev/null || exit 1 ;;
          i3)       i3-msg "[con_id=$id] focus" >/dev/null || exit 1 ;;
          x11)      wmctrl -i -a "$id" >/dev/null || exit 1 ;;
      esac
    '')
  ];
}
