# Package reference

What each package does, and why it is (or is not) in a list. Findings come from
`dumpsys package` component names, permissions, running memory, and on-device
settings, on a **Hisense Fire TV (AFTHA004 "hazel"), Fire OS 7.7.1.8**.

Confidence: **High** = the purpose is clear from components/settings.
**Medium** = inferred from component names; disabled and tested without side effects.

## Core list (`lists/core.txt`)

| Package | What it does | Confidence |
|---|---|---|
| `com.amazon.tv.acr` | Automatic Content Recognition. Identifies what is on screen, including HDMI sources, for ad targeting | High |
| `com.amazon.hybridadidservice` | Advertising ID service | High |
| `com.amazon.kso.blackbird` | "Special offers" (Kindle Special Offers) ad delivery | High |
| `com.amazon.sneakpeek` | Sponsored video previews on the home screen | High |
| `com.amazon.media.recommendations` | Recommendation feed for home-screen rows | High |
| `com.amazon.tv.democontent.provider` | In-store demo content | High |
| `com.amazon.ceviche` | Event-tracking pipeline (`TrackEventsContentProvider`, `ForceSyncRemoteConfigurationService`); named in the device's `cev_min_config` telemetry setting | High |
| `com.amazon.tv.fw.metrics` | Firmware metrics | High |
| `com.amazon.wirelessmetrics.service` | Wi-Fi metrics | High |
| `com.amazon.dp.logger` | Device logger | High |
| `com.amazon.neo.minerva.logcat` | Logcat collector for the Minerva metrics system | High |
| `com.amazon.perfc` | Performance collector | Medium |
| `com.amazon.tv.developer.dataservice` | Developer data service | Medium |
| `com.amazon.wifilocker` | Uploads saved Wi-Fi passwords to your Amazon account (`InitialUploadReceiver`, `WifiChangeReceiver`) | High |
| `com.amazon.shoptv.client`, `com.amazon.shoptv.firetv.client` | Shopping | High |
| `com.amazon.minitv.android.app` | Amazon miniTV | High |
| `com.amazon.gamehub` | Game Hub | High |
| `com.amazon.a4b.mcc` | Alexa for Business (`OpenZoomActivity`, meeting control) | High |
| `com.amazon.ods.kindleconnect` | Kindle/marketplace notifications ("Tarazed") | Medium |
| `com.amazon.tmm.tutorial`, `com.amazon.storm.lightning.tutorial` | Tutorials | High |
| `com.amazon.tv.releasenotes` | "What's new" screens | High |
| `com.amazon.tv.easyupgrade` | Migration wizard from an older Fire TV | High |
| `com.android.bips`, `com.android.printspooler` | Printing | High |
| `com.android.traceur` | System tracing | High |
| `com.android.bluetoothmidiservice` | Bluetooth MIDI | High |
| `com.android.wallpaperbackup` | Wallpaper backup | High |

## Optional list (`lists/optional.txt`)

| Package | What it does |
|---|---|
| `com.amazon.tahoe` | Amazon Kids (FreeTime). About 21 MB RAM while running |
| `com.amazon.cloud9` | Silk browser. Also pushes "Peek" cards onto the home screen |
| `com.amazon.hedwig` | Fire TV Channels: free ad-supported channels in the Live tab. Disabling it removed the "News" tile from the app row |
| `com.amazon.franktvinput` | Streaming live channels in the Live tab, with its own `LogUploaderService`. Antenna channels are unaffected |
| `com.amazon.whisperjoin.middleware.np` | Frustration-Free Setup: shares your Wi-Fi credentials to set up other Amazon devices |
| `com.ivona.orchestrator`, `com.ivona.tts.oem`, `com.svox.pico` | Text-to-speech voices, used by the VoiceView screen reader (not by Alexa) |

## Protected (`lists/protected.txt`)

Fire OS rejects `pm disable-user`, `pm uninstall --user 0`, component disabling,
`pm suspend`, `pm hide` and `am force-stop` for these. `cmd appops` still works,
so `debloat.sh` denies them `RUN_IN_BACKGROUND` and `WAKE_LOCK`. Private DNS
blocks their upload endpoints.

| Package | What it does |
|---|---|
| `com.amazon.device.crashmanager` | `READ_LOGS` + `CrashUploadService`: collects and uploads crash reports |
| `com.amazon.device.metrics` | A single `MetricsReceiver` |
| `com.fireos.usagestats.proxy` | Exposes app-usage statistics to Amazon's identity platform |
| `com.amazon.ftvads.deeplinking` | Opens the target app when a home-screen ad is clicked |
| `com.amazon.diode` | `AnalysisService`, `TtsAnalyzer`, connectivity events |
| `com.amazon.adep` | `BootloaderAnalyzerReceiver`, `AnalyzersConfigurationReceiver`: diagnostics |
| `com.amazon.tv.csapp` | Customer-service app |
| `com.amazon.device.logmanager` | **Not touched.** Uploads device logs (it can also read location), but it runs as `android.uid.system`, so changing its app-ops would affect the OS |

## Kept on purpose

These look like bloat but are needed, or disabling them breaks something people use:

| Package | Why it stays |
|---|---|
| `com.amazon.tv.launcher` | The home screen. Protected, and Fire OS will not hand the Home button to another launcher (see README) |
| `com.amazon.firebat` | Prime Video playback engine (about 100 MB RAM, but Prime Video needs it) |
| `com.amazon.venezia` | Appstore: installs and updates your apps |
| `com.amazon.vizzini`, `com.amazon.cardinal`, `com.amazon.aiondec`, `com.amazon.alexa*` | Alexa voice and its on-screen cards |
| `com.amazon.tv.livetv`, `com.amazon.tv.channelscan`, `com.droidlogic.*` | Antenna tuner and Live TV guide |
| `com.amazon.cast.sink`, `com.amazon.dialservice`, `com.amazon.whisperplay*`, `com.amazon.whisperlink.core.android`, `com.amazon.awvflingreceiver`, `com.apple.airplay.amazon.airplay` | Casting and AirPlay |
| `com.amazon.imp`, `com.amazon.dcp`, `com.amazon.identity.*` | Amazon account sign-in. Removing these breaks most of the OS |
| `com.amazon.device.software.ota`, `com.amazon.tv.forcedotaupdater.v2` | System updates |
| `com.amazon.ssm`, `com.amazon.ssmsys`, `com.amazon.cpl` | System status and captive-portal (hotel/Wi-Fi login page) handling |
| `com.amazon.device.messaging` | Push messaging that third-party apps rely on |
| `com.amazon.tv.ottssocompanionapp` | Single sign-on into streaming apps |
| `com.amazon.dpcclient` | Device policy and experiment (Weblab) client. Unclear impact, so left alone |

## Not yet identified

`com.amazon.spiderpork` (home-screen content cards), `com.amazon.aca`
(about 30 MB RAM; package recency + authentication sync), `com.amazon.katoch`,
`com.amazon.naatyam`. Contributions welcome. Test before adding them to a list.
