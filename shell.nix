# Render the report to output/stats.html and output/stats.pdf with:
#   nix-shell --run "Rscript -e 'rmarkdown::render(\"stats.Rmd\", \"all\", output_dir = \"output\")'"
{ pkgs ? import <nixpkgs> { } }:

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
}
