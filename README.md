# firetv-debloat

Strip ads, telemetry and bloat from Amazon **Fire TV** devices and Fire OS smart TVs (Hisense, Insignia, Toshiba, Fire TV Stick/Cube) over ADB.
**No root. No sideloaded apps. Everything is reversible.**

- Disables 29 ad, tracking and promo packages (plus 8 optional ones), including **ACR**, which identifies what is on your screen, even over HDMI.
- Restricts the 7 telemetry packages that Fire OS refuses to disable.
- Turns off the device's ad-tracking and usage-metrics flags.
- Blocks Amazon's ad and telemetry servers with the TV's built-in **Private DNS** (default: AdGuard DNS).
- Speeds up menus by shortening animations.
- Saves the original state first, and ships matching `restore` scripts.

Tested on a Hisense Fire TV (AFTHA004, Fire OS 7.7.1.8): 37 packages disabled, up to about 110 MB more free RAM, no crashes after reboot.
Other Fire OS devices should work. Packages a device doesn't have are skipped, so run with `--dry-run` first.

## What it does not do

**It can't remove the home-screen banner or the sponsored rows and tiles.** Amazon's launcher fetches them from the same service as your real content, so DNS can't tell them apart, and the launcher can't be disabled.
A replacement launcher was tested (see [Findings](#findings)). Fire OS adds a 5-second delay before it can take over the Home button, so this project leaves the stock launcher in place.

Alexa, antenna Live TV, HDMI inputs, casting/AirPlay, Amazon Photos and Music, the Appstore and system updates all keep working.

## Requirements

- A computer on the same network as the TV, with `bash` and `adb` ([Android platform-tools](https://developer.android.com/tools/releases/platform-tools)). This works on Linux, macOS and Windows (WSL or Git Bash).
- ADB debugging turned on, on the TV:
  1. **Settings → Device & Software** (called **My Fire TV** on some models) **→ About**. Highlight the device name and press Select **7 times**.
  2. Go back to **Developer Options** and turn **ADB debugging** on. USB debugging is not needed.
  3. Find the TV's IP address under **About → Network**.

## Usage

```bash
git clone https://github.com/armando-andre/firetv-debloat.git
cd firetv-debloat

./debloat.sh --dry-run 192.168.1.50      # preview
./debloat.sh 192.168.1.50                # core list
./debloat.sh --optional 192.168.1.50     # also Kids, Silk, free channels, VoiceView voices
./privacy.sh 192.168.1.50                # tracking flags, ad-blocking DNS, faster animations
```

On the first connection, the TV asks **"Allow USB debugging?"**. Tick *Always allow from this computer* and press OK.

To avoid typing the IP address every time, copy `config.example` to `config.local` and fill it in.

Then switch these off on the TV itself, because they sync to your Amazon account:
**Settings → Preferences → Privacy Settings**: *Device Usage Data*, *Collect App and Over-the-Air Usage*, *Interest-based Ads*.

### Scripts

| Script | What it does | Undo |
|---|---|---|
| `debloat.sh [--optional] [--dry-run] [IP]` | Disables `lists/core.txt` (and `lists/optional.txt` with `--optional`), and restricts `lists/protected.txt` | `restore.sh` |
| `privacy.sh [--dns HOST \| --no-dns] [--animations N] [--dry-run] [IP]` | Ad-tracking and metrics flags, Private DNS, animation speed | `restore-privacy.sh` |

Backups of the original package list and settings are saved in `backups/<device-serial>/`. This folder is git-ignored.

### Customizing

The lists are plain text files with one package per line. `#` starts a comment.
Comment out a line to keep that package, or add your own.
[docs/PACKAGES.md](docs/PACKAGES.md) explains every package and what evidence it is based on.

To remove apps you installed yourself, use `adb shell pm uninstall <package>`.

### After a Fire OS update

Updates can re-enable packages. Run `./debloat.sh` and `./privacy.sh` again; both are safe to re-run.

## Findings

Lessons from building this, useful if you're poking at Fire OS yourself:

- **Protected packages.** Fire OS refuses `disable-user`, `uninstall --user 0`, component disabling, `suspend`, `hide` and `force-stop` on some packages: *"Cannot disable a protected package"*. `cmd appops set <pkg> RUN_IN_BACKGROUND ignore` still works on them.
- **`adb shell` eats stdin.** Inside a `while read` loop, `adb shell` consumes the rest of the input, so only the first iteration runs. Always use `adb shell -n`.
- **Privacy toggles.** Flipping them in the TV's menu did not change the matching `settings` keys (`settingsApp:*:value`). The menu appears to store the choice server-side. Do both.
- **`pact_usage_collection_enabled` resets to `1` at every boot.** DNS blocking covers it.
- **Private DNS works** on Fire OS 7 even though the menu hides it: `settings put global private_dns_mode hostname`.
- **Replacing the launcher.**
  - `cmd package set-home-activity` returns *Success* but Fire OS ignores it.
  - Launchers that redirect the Home button through an accessibility service (tested: Projectivy) work, but only after Android's **5-second app-switch delay**. The stock home screen shows first.
  - `am force-stop` on such a launcher also silently clears `enabled_accessibility_services`.
- **Recommended DNS.** AdGuard DNS returns `127.0.0.1` for `amazon-adsystem.com` and `device-metrics-us.amazon.com` without breaking Netflix, Prime Video, YouTube or the Appstore.

## Disclaimer

Use at your own risk. Everything here is reversible (`restore.sh`, `restore-privacy.sh`, or a factory reset), but it isn't endorsed by Amazon or any TV maker.
Don't disable packages you can't identify. A broken account or launcher package can leave you needing a factory reset.

## Contributing

Issues and pull requests are welcome, especially:
- test reports from other Fire TV models and Fire OS versions;
- identifications of the packages listed under *Not yet identified* in `docs/PACKAGES.md`.

Please include `adb shell getprop ro.product.model` and `ro.build.version.name`, and say how you checked that nothing broke.

## License

[GPL-3.0](LICENSE). Free to use, study, modify and share. Derivatives must stay open source.
