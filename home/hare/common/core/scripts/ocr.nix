{pkgs, ...}: {
  home.packages = with pkgs; [
    (writeShellApplication {
      name = "xorg-ocr";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [grim slurp tesseract wl-clipboard];
      text = ''
        maim -s - | tesseract stdin stdout | xclip -in -selection clipboard
      '';
    })
    (writeShellApplication {
      name = "wl-ocr";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [grim slurp tesseract wl-clipboard];
      text = ''
        grim -g "$(slurp -d)" - | tesseract stdin stdout | wl-copy
      '';
    })
  ];
}
