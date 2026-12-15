{
  lib,
  pkgs,
  config,
  ...
}: let
  colors = config.lib.stylix.colors;

  # --- color helpers -------------------------------------------------------
  # Hex helpers take a hex string with or without '#', and return 6 hex digits
  # without '#'. They operate in sRGB. hslString returns a CSS HSL value.
  hexDigit = c: let
    digits = {
      "0" = 0;
      "1" = 1;
      "2" = 2;
      "3" = 3;
      "4" = 4;
      "5" = 5;
      "6" = 6;
      "7" = 7;
      "8" = 8;
      "9" = 9;
      a = 10;
      b = 11;
      c = 12;
      d = 13;
      e = 14;
      f = 15;
    };
  in
    digits.${lib.toLower c};

  hexByte = hex: offset:
    16
    * hexDigit (builtins.substring offset 1 hex)
    + hexDigit (builtins.substring (offset + 1) 1 hex);

  hexToRgb = hex: let
    h = lib.removePrefix "#" hex;
  in [(hexByte h 0) (hexByte h 2) (hexByte h 4)];

  clamp01 = x:
    if x < 0.0
    then 0.0
    else if x > 1.0
    then 1.0
    else x;
  clampByte = x:
    if x < 0
    then 0
    else if x > 255
    then 255
    else x;

  toByte = value: clampByte (builtins.floor (value * 255.0 + 0.5));

  rgbToHex = rgb: let
    toHex = n: let
      h = lib.toLower (lib.toHexString (clampByte (builtins.floor (n + 0.5))));
    in
      if builtins.stringLength h == 1
      then "0${h}"
      else h;
  in
    builtins.concatStringsSep "" (map toHex rgb);

  max3 = a: b: c:
    if a >= b && a >= c
    then a
    else if b >= c
    then b
    else c;

  min3 = a: b: c:
    if a <= b && a <= c
    then a
    else if b <= c
    then b
    else c;

  rgbToHsl = rgb: let
    r = builtins.elemAt rgb 0 / 255.0;
    g = builtins.elemAt rgb 1 / 255.0;
    b = builtins.elemAt rgb 2 / 255.0;
    max = max3 r g b;
    min = min3 r g b;
    delta = max - min;
    lightness = (max + min) / 2.0;
    saturation =
      if delta == 0.0
      then 0.0
      else if lightness < 0.5
      then delta / (max + min)
      else delta / (2.0 - max - min);
    hue =
      if delta == 0.0
      then 0.0
      else if max == r
      then
        ((g - b) / delta)
        / 6.0
        + (
          if g < b
          then 1.0
          else 0.0
        )
      else if max == g
      then ((b - r) / delta) / 6.0 + (1.0 / 3.0)
      else ((r - g) / delta) / 6.0 + (2.0 / 3.0);
  in {inherit hue lightness saturation;};

  hueToRgb = p: q: t: let
    t' =
      if t < 0.0
      then t + 1.0
      else if t > 1.0
      then t - 1.0
      else t;
  in
    if t' < (1.0 / 6.0)
    then p + (q - p) * 6.0 * t'
    else if t' < (1.0 / 2.0)
    then q
    else if t' < (2.0 / 3.0)
    then p + (q - p) * ((2.0 / 3.0) - t') * 6.0
    else p;

  hslToRgb = {
    hue,
    saturation,
    lightness,
  }: let
    q =
      if lightness < 0.5
      then lightness * (1.0 + saturation)
      else lightness + saturation - lightness * saturation;
    p = 2.0 * lightness - q;
    channel = t:
      if saturation == 0.0
      then lightness
      else hueToRgb p q t;
  in [
    (toByte (channel (hue + (1.0 / 3.0))))
    (toByte (channel hue))
    (toByte (channel (hue - (1.0 / 3.0))))
  ];

  adjustLightness = amount: hex: let
    hsl = rgbToHsl (hexToRgb hex);
  in
    rgbToHex (hslToRgb (hsl // {lightness = clamp01 (hsl.lightness + amount);}));

  adjustSaturation = amount: hex: let
    hsl = rgbToHsl (hexToRgb hex);
  in
    if hsl.saturation == 0.0
    then rgbToHex (hexToRgb hex)
    else rgbToHex (hslToRgb (hsl // {saturation = clamp01 (hsl.saturation + amount);}));

  # CSS-compatible HSL string, rounded to whole degrees/percentages.
  hslString = hex: let
    hsl = rgbToHsl (hexToRgb hex);
    hue = builtins.toString (builtins.floor (hsl.hue * 360.0 + 0.5));
    saturation = builtins.toString (builtins.floor (hsl.saturation * 100.0 + 0.5));
    lightness = builtins.toString (builtins.floor (hsl.lightness * 100.0 + 0.5));
  in "hsl(${hue}, ${saturation}%, ${lightness}%)";

  lightnessVariants = {
    dark = -0.05;
    darker = -0.10;
    darkest = -0.20;
    light = 0.05;
    lighter = 0.10;
    lightest = 0.20;
  };

  saturationVariants = {
    saturated = 0.07;
    desaturated = -0.07;
  };

  variantFns =
    lib.mapAttrs (_: amount: adjustLightness amount) lightnessVariants
    // lib.mapAttrs (_: amount: adjustSaturation amount) saturationVariants
    // builtins.listToAttrs (
      lib.concatMap (
        lightnessName:
          map (
            saturationName: {
              name = "${lightnessName}-${saturationName}";
              value = hex:
                adjustSaturation (saturationVariants.${saturationName})
                (adjustLightness (lightnessVariants.${lightnessName}) hex);
            }
          ) (builtins.attrNames saturationVariants)
      ) (builtins.attrNames lightnessVariants)
    );

  baseNames = [
    "base00"
    "base01"
    "base02"
    "base03"
    "base04"
    "base05"
    "base06"
    "base07"
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
    "base0F"
  ];

  variantNames = builtins.attrNames variantFns;

  # Every base16 color gets an extra key such as:
  #   base03-dark, base03-darker, ..., base0D-saturated, ...
  # plus combined lightness+saturation keys such as:
  #   base03-dark-saturated, base03-dark-desaturated, ...
  # Use them in Mustache as, for example: fill="#{{base03-dark-desaturated}}"
  derivedAttrs = builtins.listToAttrs (
    lib.concatMap (
      base:
        map (
          variant: {
            name = "${base}-${variant}";
            value = variantFns.${variant} colors.${base};
          }
        )
        variantNames
    )
    baseNames
  );

  # HSL equivalents: base03-hsl, base03-dark-hsl, base03-dark-desaturated-hsl, ...
  # These are complete CSS values, e.g. hsl(225, 32%, 76%), so do not prepend '#'.
  hslAttrs = builtins.listToAttrs (
    map (
      name: {
        name = "${name}-hsl";
        value = hslString derivedAttrs.${name};
      }
    ) (builtins.attrNames derivedAttrs)
  );

  baseHslAttrs = builtins.listToAttrs (
    map (
      base: {
        name = "${base}-hsl";
        value = hslString colors.${base};
      }
    )
    baseNames
  );

  # The // route keeps arbitrary key names; .override would filter them through
  # base16.nix's color normalization.
  derivedColors = colors // baseHslAttrs // derivedAttrs // hslAttrs;

  commonality-base16 = let
    kvconfig = derivedColors {
      template = lib.custom.relativeToRoot "shared/commonality.svg.mustache";
      extension = ".kvconfig";
    };
    svg = derivedColors {
      template = ./kvantum.svg.mustache;
      extension = ".svg";
    };
  in
    pkgs.runCommandLocal "base16-kvantum" {} ''
      directory="$out/share/Kvantum/myBase16Kvantum"
      mkdir --parents "$directory"
      cp ${kvconfig} "$directory/myBase16Kvantum.kvconfig"
      cp ${svg} "$directory/myBase16Kvantum.svg"
    '';
  myKvantumPackage = let
    kvconfig = derivedColors {
      template = ./kvconfig.mustache;
      extension = ".kvconfig";
    };
    svg = derivedColors {
      template = ./kvantum.svg.mustache;
      extension = ".svg";
    };
  in
    pkgs.runCommandLocal "base16-kvantum" {} ''
      directory="$out/share/Kvantum/myBase16Kvantum"
      mkdir --parents "$directory"
      cp ${kvconfig} "$directory/myBase16Kvantum.kvconfig"
      cp ${svg} "$directory/myBase16Kvantum.svg"
    '';
  CommonalitySolStylix = let
    kvconfig = derivedColors {
      template = ./CommonalitySolStylix/CommonalitySol.kvconfig.mustache;
      extension = ".kvconfig";
    };
    svg = derivedColors {
      template = ./CommonalitySolStylix/CommonalitySol.svg.mustache;
      extension = ".svg";
    };
  in
    pkgs.runCommandLocal "base16-kvantum" {} ''
      directory="$out/share/Kvantum/CommonalitySolStylix"
      mkdir --parents "$directory"
      cp ${kvconfig} "$directory/CommonalitySolStylix.kvconfig"
      cp ${svg} "$directory/CommonalitySolStylix.svg"
    '';
in {
  qt.kvantum = {
    enable = true;
    settings = {
      # Applications = {
      #   KvArc = [
      #     "app1"
      #     "app2"
      #   ];
      #   KvFlat = [
      #     "app3"
      #   ];
      # };
      # General = {
      #   theme = lib.mkForce "CommonalitySolStylix";
      # };
    };
    themes = with pkgs; [
      myKvantumPackage
      commonality-base16
      gruvbox-kvantum
      catppuccin-kvantum
      CommonalitySolStylix
    ];
  };

  xdg.configFile = {
    "Kvantum/commonality" = {
      source = ./commonality;
      recursive = true;
    };
    "Kvantum/catppuccin-frappe-green" = {
      source = ./catppuccin-frappe-green;
      recursive = true;
    };
  };
}
