# firetv-debloat

Scripts to strip ads, telemetry and bloat from my Hisense Fire TV over ADB. No root, and everything can be undone.

    ./debloat.sh <tv-ip>     # disable the packages in lists/
    ./privacy.sh <tv-ip>     # tracking flags, ad-blocking DNS, faster animations
    ./restore.sh <tv-ip>     # undo (and restore-privacy.sh)

Ran in (AFTHA004, Fire OS 7.7.1.8). 
It can't remove the sponsored rows on the home screen.

What each package is: [docs/PACKAGES.md](docs/PACKAGES.md).

GPL-3.0
