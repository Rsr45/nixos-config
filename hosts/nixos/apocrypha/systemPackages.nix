{
  pkgs,
  pkgsUnstable,
  ...
}: {
  environment.systemPackages = with pkgs; [
    groff
    dmenu
    droidcam # FIXME: re enable kernel module etc...
    scrcpy
    wl-screenrec # gpu heavy
    wf-recorder # cpu heavy
    keepassxc
    newsboat
    tutanota-desktop
    cmus
    moc
    edir
    xcolor # colorpicker
    hyprpicker # colorpicker
    # ouch
    # miru # zoom
    # inputs.tagstudio.packages.${pkgs.stdenv.hostPlatform.system}.tagstudio # build error

    digikam
    gimp-with-plugins

    dash
    w3m-full

    caligula # burn isos to disk
    lm_sensors
    htop

    ffmpeg-full
    ffmpegthumbnailer
    gawk
    jq
    vulnix
    kdePackages.filelight
    wl-kbptr
    syncthingtray

    parallel
    # xprompt
    readest

    # basic deps
    kdePackages.akonadi
    kdePackages.akonadi-import-wizard
    kdePackages.kdepim-runtime
    # pim manager
    kdePackages.kontact
    # kmail deps
    # kdePackages.akonadiconsole
    # kdePackages.akonadi-search
    # kdePackages.kmail-account-wizard
    # kdePackages.kmail

    beeper
    fluffychat
    kid3-qt
    goldendict-ng
    qview
    imv
    feh
    audacious
    audacious-plugins

    kdePackages.okular
    kdePackages.kdenlive
    kdePackages.kleopatra
    metadata-cleaner
    awww

    # Thumnail/Preview/Media info
    # chafa
    ueberzugpp
    pistol # lf/ranger previewer
    vips
    epub-thumbnailer
    poppler-utils
    mediainfo
    ffmpegthumbnailer

    xclip
    wl-clipboard
    xev
    wev

    # ps3iso-utils
    # ps3-disc-dumper

    libnotify
    pwvucontrol
    # rofi
    # warp
    # python3
    xdpyinfo
    xdotool

    ## Screenshot and such
    grim
    slurp
    satty

    maim
    tesseract
    # xwayland-satellite

    # wiremix
    trashy

    # --- Bar/Framework ---
    quickshell
    # inputs.quickshell.packages.${system}.default
    # inputs.caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli

    imagemagick
    aria2
    # --- EMU ---
    (heroic.override {
      extraPkgs = pkgs':
        with pkgs'; [
          gamescope
          gamemode
        ];
    })
    ppsspp
    pcsx2
    uzdoom
    # crispy-doom # # use thi or dsda or woof>>
    # dsda-doom
    # woof-doom
    # eternity

    libsecret
    bcal
    pdd
    kalker
    qalculate-qt

    alejandra
    pngquant
    oxipng
  ];
}
