# Render the report with:
#   nix-shell --run "Rscript -e 'rmarkdown::render(\"stats.Rmd\")'"
{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  packages = [
    pkgs.pandoc
    (pkgs.rWrapper.override {
      packages = with pkgs.rPackages; [ knitr maps rmarkdown tidyverse ];
    })
  ];
}
