# firetv-debloat

The scripts I use to strip ads, telemetry and bloat from my Hisense Fire TV over ADB. No root, and everything can be undone.

    ./debloat.sh <tv-ip>     # disable the packages in lists/
    ./privacy.sh <tv-ip>     # tracking flags, ad-blocking DNS, faster animations
    ./restore.sh <tv-ip>     # undo (and restore-privacy.sh)

I've only run it on mine (AFTHA004, Fire OS 7.7.1.8). Other Fire OS devices will probably work, but try `--dry-run` first. It can't remove the sponsored rows on the home screen. I run it again after every Fire OS update.

What each package is: [docs/PACKAGES.md](docs/PACKAGES.md).

GPL-3.0
