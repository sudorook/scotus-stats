# SCOTUS stats

Statistics on the justices of the U.S. Supreme Court from 1790 to 2022: their ages,
backgrounds, time on the court and reasons for leaving.

## Building the report

With [Nix](https://nixos.org/download/) installed:

```sh
nix-shell --run ./render.sh
```

This writes `output/index.html` and `output/stats.pdf`. `stats.R` prepares the data and
`stats.Rmd` is the report.

## Data

`justicesdata2022.csv` is the
[U.S. Supreme Court Justices Database](https://epstein.wustl.edu/justicesdata)
(October 2022) by Lee Epstein, Thomas G. Walker, Nancy Staudt, Scott Hendrickson and
Jason Roberts. The [codebook](https://epstein.wustl.edu/s/justicesdataCodebook2022.pdf)
explains its variables.

## Licence

The code is licensed under [GPL-3.0-or-later](LICENSES/GPL-3.0-or-later.txt). The
licence does not cover the data.
