# Render the report with: nix-shell --run ./render.sh
{ pkgs ? import
    # nixos-26.11, pinned so that every machine builds with the same versions.
    (builtins.fetchTarball {
      url = "https://releases.nixos.org/nixos/26.11/nixos-26.11.937.dd3cfcafd316/nixexprs.tar.xz";
      sha256 = "sha256-kTFKIqEYYC5XSV9vsMic8DpG/0cu+c0KPrglSt/AA0E=";
    })
    { }
}:

pkgs.mkShell {
  packages = [
    pkgs.pandoc
    (pkgs.rWrapper.override {
      packages = with pkgs.rPackages; [ knitr maps rmarkdown tidyverse ];
    })
    # LaTeX for the PDF, with the packages pandoc's template uses.
    (pkgs.texliveSmall.withPackages (ps: with ps; [
      bookmark footnotehyper framed microtype multirow parskip upquote xurl
    ]))
  ];

  # Use the same chart font everywhere, including on CI machines without fonts.
  FONTCONFIG_FILE = pkgs.makeFontsConf { fontDirectories = [ pkgs.dejavu_fonts ]; };
}
