{...}: {
  imports = [
    # ========== X ==========
    # Never to be removed at all must have ...
    common/core
    common/optional/xdg-mime.nix
    # ========== X ==========
    # WM/DE homemanager eq
    # common/optional/xdg-portal.nix
    common/optional/gtk.nix
    # common/optional/sway.nix
    common/optional/hyprland.nix
    # common/optional/i3status-rs.nix
    common/optional/quickshell.nix
    common/optional/waybar.nix
    # common/optional/dunst.nix
    # common/optional/wallust.nix

    common/optional/stylix.nix
    common/optional/font.nix
    common/optional/mail.nix
    common/optional/neomutt.nix
    # common/optional/thunderbird.nix
    common/optional/kdeconnect.nix

    # ========== X ==========
    #
    common/optional/flatpak
    common/optional/mpd.nix
    common/optional/tmux.nix
    # common/optional/foot.nix
    # common/optional/alacritty.nix
    common/optional/fastfetch.nix
    common/optional/sioyek.nix
    common/optional/zathura.nix
    # common/optional/fuzzel.nix
    # common/optional/eww
    common/optional/bemenu.nix

    common/optional/typst.nix
    common/optional/latex.nix
    common/optional/pandoc.nix
    ## ========= Editors =========
    common/optional/editors/nixCats
    # common/optional/editors/helix
    common/optional/editors/emacs
    common/optional/direnv.nix
    # ========== X ==========
    #
    common/optional/libreoffice.nix
    common/optional/inkscape.nix
    common/optional/browsers/firefox
    # common/optional/browsers/qutebrowser.nix
    common/optional/browsers/brave.nix

    # ========== X ==========
    ## organize them to probably
    common/optional/packages/default.nix
  ];
}
