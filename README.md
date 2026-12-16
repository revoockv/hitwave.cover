<img src="assets/icon/app_icon.svg" alt="Hitwave Cover" width="128">

# Hitwave Cover

**English** · [Меджусловјанскы](README.isv.md)

[![Support the project](https://img.shields.io/badge/%E2%99%A5_Support_the_project-3B9EFF?style=for-the-badge)](https://donatello.to/revoockv)

Hitwave Cover keeps your song lyrics and your cover recordings in one place. Open a song, let the
lyrics scroll at your pace, sing along and record a take — the app cleans up the sound on the
device, keeps every take next to its song and counts how much you practice. A tuner is built in.

Built with Flutter for Android, iOS, macOS, Windows, Linux and the web.

## Screenshots

| Home | Lyrics | My covers | Statistics | Tuner | Vocal enhancement |
| --- | --- | --- | --- | --- | --- |
| ![Home](docs/screenshots/phone_home.png) | ![Lyrics](docs/screenshots/phone_lyrics.png) | ![My covers](docs/screenshots/phone_covers.png) | ![Statistics](docs/screenshots/phone_stats.png) | ![Tuner](docs/screenshots/phone_tuner.png) | ![Vocal enhancement](docs/screenshots/phone_enhance.png) |

![Home on a wide screen](docs/screenshots/wide_home.png)

![Lyrics on a wide screen](docs/screenshots/wide_lyrics.png)

### Themes

Four styles — light and dark glass, light and dark neumorphism — and fifteen accent colors, chosen in Settings;
a new theme, accent or language flows in smoothly:

![Settings and the four theme styles](docs/screenshots/themes.png)

The screenshots are made from demo songs by `integration_test/readme_screenshots_test.dart` (see Development).

## Features

### Songs and lyrics

- A library of songs with artist, title, album and lyrics: add, edit and delete them.
- Search by song or artist; sort by artists, A–Z, recently opened or by the number of covers.
- The lyrics page scrolls the text by itself. The speed and the lead-in before the first line are
  remembered for every song.
- **Chords** are coloured: chord lines (`Am   F   C`), runs of chords before words (`Intro: Em G`), chords in
  brackets — also glued to a word as ChordPro writes them (`[Am]We folded every [F]promise`). A tap on a chord that
  is really a word (`A girl to hold`) keeps it as text; a tap on it again makes it a chord.
- **Tablatures** keep their columns in a fixed-width font and shrink to fit the screen.

### Recording covers

- Tick **Record** and press **Start**: the take is recorded while the lyrics scroll.
- Choose the microphone; the app warns about a silent take.
- **Vocal enhancement** runs on the device in pure Dart
  ([revoockv_audio_enhance](https://pub.dev/packages/revoockv_audio_enhance)): it removes rumble and steady noise,
  evens out the loudness and, optionally, trims the silence before and after the singing. The
  original and the enhanced take are both kept.
- Takes are kept as **FLAC**: lossless, so not a single sample changes, at about half the size of WAV. The takes of
  older versions are converted in the background, and a device with an older version still gets WAV.
- **Your own sound**: Settings → Recording → **Vocal enhancement**. Pick a starting point (Natural, Studio,
  Loudness only, Classic), move the seven main sliders (noise reduction, clarity, brightness, boom, soft “s”,
  evenness, loudness) or any of the 37 values under **Advanced**, and listen to a test clip as it is and
  enhanced before you record. New takes and **Enhance again** use these settings; **Reset to default** brings
  back the original sound.
- Listen to the takes, share one as MP3 (with a ready caption) or show it in its folder.
- **My covers**: every take of every song in one list, with search.

### Tuner

- Guitar, ukulele, bass and violin in standard tuning, or any note (chromatic).
- The needle follows the string in real time (about 47 readings a second) on a scale of ±50 cents, with the nearest
  string and what to do (tune up, tune down, in tune); the pitch is read to a fraction of a cent.
- Its own tab and a button on the lyrics page; the microphone is freed when the tuner or the app is hidden.

### Practice

- The time spent with each song is counted on its own; untick **Practice** on the lyrics page to only scroll the
  lyrics (or only record a take) without counting it.
- Statistics: today, this week and this month, the day streak, the number of takes, a month
  calendar of practice days and the most practiced songs.
- The home tab shows the recently opened songs and the recently played covers.

### Sync and backup

- Everything stays on the device; there is no account to create.
- **Sync between devices** over the local Wi‑Fi network: one device shows a QR code, the other
  scans it. Songs, covers, practice and history are merged; nothing is deleted without asking —
  the app shows the differences and lets you choose what to do on both devices.
- **Transfer by QR codes** for the web version, or without Wi‑Fi: one device shows changing QR codes, the other reads
  them with its camera and lets you choose what to take. It carries songs, practice and history; covers are too big.
  There is one pair of buttons for both ways: **Show QR code** asks what the other device is, and **Scan QR code**
  reads either kind of code.
- **Backup**: export the songs, practice and history to a file; with the takes, the file is a ZIP archive. An import
  compares the file with the device and lets you choose what to take, like the sync does. It works on every platform,
  so a file also moves everything between the web version and the apps.
- **Songbook (PDF)**: every song with its chords and tabs, each from a new page, after contents whose lines jump to
  the songs; the songs are bookmarks too, and every song page links back to the contents. Print it or read it anywhere.
- **Settings → Data** also clears the songs, the covers, the practice statistics or the history.

### Settings

- **Language**: English (default) or Interslavic (Medžuslovjansky, written in Cyrillic).
- **Theme**: light or dark glass, light or dark neumorphism.
- **Accent color**: one of fifteen.
- **Recording → Vocal enhancement**: how takes are cleaned and mastered, with a test clip (see Recording covers).
- **Support**: write to the author or open the page of the project on GitHub.

## Getting started

Requirements: Flutter (Dart `^3.12`); Xcode for iOS and macOS, Android Studio for Android. On Linux the QR scanner
also needs GStreamer: `sudo apt install libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev gstreamer1.0-plugins-good`.

```bash
flutter pub get
flutter run
```

The web version is an installable app (PWA): `tool/build_web.sh` builds it into `build/web`, with a service worker
(`web/service_worker.js`) that keeps every file in the browser, so it opens without a network. A new version downloads
in the background and starts the next time the app is opened. Serve it over HTTPS (browsers allow the offline mode and
the microphone only there and on `localhost`); for a subfolder pass `--base-href /folder/`. `flutter build web` alone
makes a version without the offline mode.

A browser gives a page no folder, so the takes are kept in its storage (IndexedDB, `BrowserFilesDataSource`), and the
enhancement and the MP3s are made in a Web Worker: `tool/build_web.sh` compiles it from `lib/audio_worker.dart`. Under
`flutter run -d chrome` there is no worker, and the page stands still during that work.

The web version syncs with other devices through changing QR codes (Sync → Show QR code → The web version).

**GitHub Pages.** `.github/workflows/pages.yml` publishes the web version at `https://<owner>.github.io/<repository>/`
with every release, when it reaches main (or by hand, "Run workflow"); once, set Settings → Pages → Source to "GitHub Actions". Users open
the address and save the app: Safari → Share → Add to Home Screen on an iPhone, "Install" in Chrome. All the sites of
one GitHub account share one address, and with it the storage of the browser, so the app names its storage with the
prefix `hitwave_cover_` (`LocalStorageService.webPrefix`) and its caches `hitwave-…`: other web apps beside it do not
touch its data.

## Development

- **Architecture**: clean architecture by the `revoockv-original@2.0.0` template of the
  [revoockv-flutter-clean-arch](https://github.com/revoockv/revoockv-flutter-clean-arch) skill (see `.clean_arch.toml`); its linter checks the code in CI: every feature in `lib/features/<feature>/` has `data`, `domain` and
  `presentation` layers; state lives in repositories as `ValueNotifier` and reaches the UI through
  use cases and `watch_it`; dependencies are registered with GetIt.
- **Errors**: operations return `Result<T, F>`, where `F` is the failure enum of the feature; its
  text is chosen in `presentation/l10n/`.
- **Translations**: [slang](https://pub.dev/packages/slang). The texts are in
  `lib/core/presentation/l10n/en.i18n.json` and `isv.i18n.json`; after changing them run
  `dart run slang`.
- **Themes**: `lib/core/presentation/theme.dart` builds the theme of a style, a brightness and an
  accent; `SurfaceWidget` draws glass or neumorphic panels.
- **Storage**: Hive on the device.

```bash
tool/check.sh   # analyze, tests and the architecture linter — exactly what CI runs
```

**The skill's version** is pinned: `tool/clean_arch_skill_version` holds a release tag of the skill, and
`tool/check.sh` (locally and in CI) lints with the linter of that tag, so a change in the skill never changes the
result of an old commit. To move the project to a newer skill, change the tag (and `.clean_arch.toml` when a new
template version is wanted) in one commit. To try an unreleased skill once:
`CLEAN_ARCH_DIR=~/.agents/skills/revoockv-flutter-clean-arch tool/check.sh`.

**Release**: `tool/release.sh X.Y.Z` on `develop`, after the CI of `develop` passed. It refuses to run on a
dirty or unpushed `develop`, on a version that is not higher or a tag that exists, without notes in the changelog, and
when the checks fail; then it merges into `main`, tags `vX.Y.Z` and pushes everything at once. A tag is never moved: a
failed release is fixed on `develop` and released as the next patch version.

**Changelog**: every change that a user notices gets a line under **Unreleased** in [CHANGELOG.md](CHANGELOG.md), as a
breaking change, a feature or a fix; `tool/release.sh` turns the section into the new version and checks that the number
fits it (semver). `tool/release_notes.sh` makes the notes of the GitHub release from it, with download links and
install instructions. Do not edit the notes on GitHub: a change of `CHANGELOG.md` on `develop` writes them all again.

**CI** (`.github/workflows/ci.yml`): every push to `develop` and every pull request runs
`flutter analyze`, the tests and the architecture linter. A pushed tag `vX.Y.Z` also builds the app
for Android (APK), Windows, Linux and the web and attaches the builds to the GitHub release of that tag;
**Run workflow** in the Actions tab makes the same builds as workflow artifacts. The macOS build is off for now
(GitHub's macOS runners are often unavailable): build it on a Mac with `flutter build macos --release` and add
it to the release by hand, then run the **Release notes** workflow to give it a download link.
The Windows build is not signed, so Windows asks to confirm the first start.

**Screenshots**: run on macOS (the demo data lives in its own storage folder and is deleted afterwards),
then copy the PNGs from the printed folder to `docs/screenshots/` (`themes.png` is `phone_settings` and the four
`look_*` shots side by side, at half size):

```bash
flutter test integration_test/readme_screenshots_test.dart -d macos \
  --dart-define=HITWAVE_STORAGE_FOLDER=readme_screenshots
```

The demo songs, practice and takes are made up (`integration_test/demo_data.dart`). The same data, with long
practice, drives the layout check: every screen on a 320 px phone in both languages, failing on any text that
overflows, and leaving the screenshots for a look at cut texts:

```bash
flutter test integration_test/narrow_layout_test.dart -d macos \
  --dart-define=HITWAVE_STORAGE_FOLDER=narrow_layout
```

Git: `develop` collects the work; every change has its own branch — `feature/NNN-name`,
`fix/NNN-name`, `refactor/NNN-name`, `docs/NNN-name` — with commits `[TYPE-NNN] …`, merged into
`develop` with `--no-ff`.

## License

[MIT](LICENSE): free to use, change and share, also commercially, keeping the copyright notice.

The fixed-width font of the tablatures, Roboto Mono, is under the
[Apache License 2.0](assets/fonts/LICENSE-RobotoMono.txt); the packages the app uses keep their own licenses.
