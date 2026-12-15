{pkgs, config, ...}: {
  home.packages = with pkgs; let
    exifdata = "-EXIF:DateTimeOriginal=\"$(date -d \"@$TIMESTAMP\" '+%Y:%m:%d%H:%M:%S')\" -OffsetTimeOriginal=\"$(date -d \"@$TIMESTAMP\" '+%:z')\" -EXIF:CreateDate=\"$(date -d \"@$TIMESTAMP\" '+%Y:%m:%d%H:%M:%S')\" -OffsetTimeDigitized=\"$(date -d \"@$TIMESTAMP\" '+%:z')\" -UserComment=\"$USER_COMMENT\"";
  in [
    (writeShellApplication {
      name = "wl-ss";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [
        grim
        wl-clipboard
        exiftool
        libnotify
      ];
      text = ''
        SCREENSHOT_DIR="${config.xdg.userDirs.pictures}/Screenshots"
        TIMESTAMP="$(date +%s)"
        FILENAME="$(date -d "@$TIMESTAMP" '+%Y%m%dT%H%M%S')__screenshot.png"
        FILEPATH="$SCREENSHOT_DIR/$FILENAME"
        USER_COMMENT="Screenshot"

        grim "$FILEPATH"
        exiftool -overwrite_original ${exifdata} "$FILEPATH"
        wl-copy < "$FILEPATH"
        notify-send "Screenshot Captured" "Saved to: $FILEPATH"
      '';
    })

    (writeShellApplication {
      name = "wl-ss-region";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [
        grim
        slurp
        wl-clipboard
        exiftool
        libnotify
        coreutils
      ];
      text = ''
        SCREENSHOT_DIR="${config.xdg.userDirs.pictures}/Screenshots"
        TIMESTAMP="$(date +%s)"
        FILENAME="$(date -d "@$TIMESTAMP" '+%Y%m%dT%H%M%S')__screenshot_region.png"
        FILEPATH="$SCREENSHOT_DIR/$FILENAME"
        USER_COMMENT="Screenshot Region"

        grim -g "$(slurp -d)" "$FILEPATH"
        exiftool -overwrite_original ${exifdata} "$FILEPATH"
        wl-copy < "$FILEPATH"
        notify-send "Screenshot Captured" "Saved to: $FILEPATH"
      '';
    })

    (writeShellApplication {
      name = "xorg-ss";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [
        maim
        xclip
        exiftool
        libnotify
      ];
      text = ''
        SCREENSHOT_DIR="${config.xdg.userDirs.pictures}/Screenshots"
        TIMESTAMP="$(date +%s)"
        FILENAME="$(date -d "@$TIMESTAMP" '+%Y%m%dT%H%M%S')__screenshot.png"
        FILEPATH="$SCREENSHOT_DIR/$FILENAME"
        USER_COMMENT="Screenshot"

        maim "$FILEPATH"
        exiftool -overwrite_original ${exifdata} "$FILEPATH"
        xclip -selection clipboard -t image/png < "$FILEPATH"
        notify-send "Screenshot Captured" "Saved to: $FILEPATH"
      '';
    })

    (writeShellApplication {
      name = "xorg-ss-region";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [
        maim
        xclip
        exiftool
        libnotify
      ];
      text = ''
        SCREENSHOT_DIR="${config.xdg.userDirs.pictures}/Screenshots"
        TIMESTAMP="$(date +%s)"
        FILENAME="$(date -d "@$TIMESTAMP" '+%Y%m%dT%H%M%S')__screenshot_region.png"
        FILEPATH="$SCREENSHOT_DIR/$FILENAME"
        USER_COMMENT="Screenshot Region"

        maim -s "$FILEPATH"
        exiftool -overwrite_original ${exifdata} "$FILEPATH"
        xclip -selection clipboard -t image/png < "$FILEPATH"
        notify-send "Screenshot Captured" "Saved to: $FILEPATH"
      '';
    })
  ];
}
