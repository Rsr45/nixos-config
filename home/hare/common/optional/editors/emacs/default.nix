{
  pkgs,
  pkgsUnstable,
  pkgsStable,
  inputs,
  config,
  ...
}: let
  inherit (builtins) toString;
in {
  programs.emacs = {
    enable = true;
    # package = pkgs.emacs-gtk;
    extraConfig = ''
      (add-to-list 'default-frame-alist
             '(font . "${config.stylix.fonts.monospace.name}-${toString config.stylix.fonts.sizes.terminal}"))

      ${builtins.readFile ./emacs.el}
    '';
    extraPackages = epkgs:
      with epkgs; [
        nix-mode
        nix-ts-mode
        typst-ts-mode
        markdown-mode
        haskell-mode
        rust-mode
        typescript-mode
        go-mode
        clojure-mode
        # dap-mode
        straight
        tree-sitter
        # parinfer-rust-mode
        # flycheck
        # flycheck-rust
        # flycheck-golangci-lint
        treesit-grammars.with-all-grammars
        inputs.nix-qml-support.packages.${pkgs.stdenv.hostPlatform.system}.tree-sitter-qmljs
        inputs.nix-qml-support.packages.${pkgs.stdenv.hostPlatform.system}.qml-ts-mode
        tree-sitter-langs
        vterm
        evil
        evil-collection
        evil-surround
        evil-terminal-cursor-changer
        dirvish
        dired-narrow
        dired-filter
        denote
        kdeconnect
        magit
        diff-hl
        vi-tilde-fringe
        marginalia
        apheleia
        fussy
        hotfuzz
        corfu
        fzf
        cape
        pkgsUnstable.emacsPackages.vertico
        fzf-native
        orderless
        consult
        flash
        page-break-lines
        direnv
        flycheck
        dired-duplicates
      ];
  };

  home.packages = with pkgs; [
    # vterm etc
    cmake
    gcc
    ruff
    libtool
    nixd
    bash-language-server
    lua-language-server
    # req
    graphviz
    plantuml
    # texlab
    pkgsStable.zotero
    # (aspellWithDicts (
    #   dicts:
    #     with dicts; [
    #       en
    #       en-computers
    #       en-science
    #       tr
    #     ]
    # ))
  ];
}
