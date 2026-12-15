{pkgs, ...}: {
  home.packages = with pkgs; [
    (pkgs.texliveBasic.withPackages (
      ps:
        with ps; [
          dvisvgm
          dvipng # for preview and export as html
          wrapfig
          amsmath
          ulem
          hyperref
          capt-of
          # additional
          latexmk
          cm-super
          fontspec
          # add to emacs config
          #(setq org-latex-compiler "lualatex")
          #(setq org-preview-latex-default-process 'dvisvgm)
        ]
    ))
  ];
}
