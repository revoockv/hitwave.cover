# Changelog

What changed for the people who use Hitwave Cover. The notes of every
[GitHub release](https://github.com/revoockv/hitwave.cover/releases) are made from this file.

Versions follow [Semantic Versioning](https://semver.org): fixes raise the last number, features the middle one,
breaking changes the first one. Write a change under **Unreleased** in the branch that makes it, in plain words, below
`### Breaking changes`, `### Features` or `### Fixes`; `tool/release.sh` gives the section its version and date.

## [Unreleased]

### Features

- The scroll speed is shown in pixels per second, from 1 to 40, and every step of the slider changes it. The fastest
  speed is twice what it was; songs keep the speed saved with them.

- Sync lets you choose everything: the practice statistics song by song, and the recently opened and played ones. Songs,
  covers, statistics and history each have a checkbox for all of them, so you can sync only the statistics.
- Practice that you deleted can be brought back from the other device.
- Import shows what the file has and this device does not, and what differs, and you tick what to take: songs, covers,
  practice, history. What would replace or delete something of yours is not ticked at first. This replaces the question
  about every song; "Keep both" is gone.
- Sync works with the web version too, without any network: one device shows changing QR codes, the other reads them
  with its camera, and you tick what to take. This carries songs, practice and history; covers go by Export and Import.
  Reading the codes also works in the web version on iPhones before iOS 16.4.
- In the lists of sync and import, a category's changes hide behind its heading: tap it to show or hide them. Long lists
  start hidden; the heading still says how many are ticked.
- Takes are kept as FLAC instead of WAV: lossless, so the sound is exactly the same, and about half the size, which
  makes backups, sync and the storage of the web version lighter. Your older takes are converted in the background,
  each checked sample by sample before its WAV is deleted. Sync with a device that has an older version of the app
  still works: it gets WAV.
- A backup also holds the practice statistics and the history, so a file can move everything between any two devices,
  the web version included. Backups of the older versions still open.
- The web version installs like an app and opens without a network. An update downloads in the background and starts
  the next time you open the app.
- The web version records covers: takes are kept in the browser, and you can play, enhance, share and back them up like
  in the other versions. The browser allows the microphone only on HTTPS sites.
- In the web version, Settings → Data shows how much space the app takes in the browser and how much it has, warns
  when it is nearly full, and says when the browser may delete the data, so you know to keep a backup.
- Settings → Data → Songbook (PDF) makes a PDF of all your songs with their chords and tabs: each song starts on a
  new page, and the contents at the beginning jump to the songs when tapped. Chords stay over their words and the tabs
  keep their columns; a tab too wide for the page is printed smaller instead of wrapping. Songs in any language print:
  text in other scripts (Chinese, Arabic, Hindi…) is drawn by your device with its own fonts.
- Sync has one pair of buttons: Show QR code asks whether the other device is the app on the same Wi‑Fi or the web
  version (or a device without Wi‑Fi) and shows the right code, and Scan QR code reads either kind.
- The web version is published on GitHub Pages with every release, ready to be saved as an app. Its data is stored
  under its own names, so other web apps at the same address cannot mix with it.

### Fixes

- In Interslavic the sort by name is called A–Z, as in English, and words of the texts were checked against the
  dictionary.
- Sync no longer offers deleted practice again and again without bringing it back.
- The lyrics scroll at the same speed on slow and fast devices.
- The web version starts again.

## [1.3.0] - 2026-12-10

### Features

- **Your own vocal sound**: Settings → Recording → Vocal enhancement. Start from a preset (Natural, Studio, Loudness
  only, Classic), move seven main sliders or any of the 37 values under Advanced, and go back with Reset to default.
- A test clip plays as it is and enhanced, so you hear your settings before you record.

### Fixes

- Interslavic texts are checked word by word against the dictionary and corrected.

## [1.2.0] - 2026-12-03

### Breaking changes

- **Android: this version does not install over 1.1.0 or older**, because releases are now signed with one permanent
  key. Share a backup with the takes included (Settings → Data), uninstall the old version, install this one and import
  the backup. A backup has no practice statistics: to keep them, sync with another device before you uninstall, and
  back afterwards. Later versions install over this one.

### Features

- The QR scanner for syncing also works on Windows and Linux, and no longer needs Google services on Android.
- Settings → Support: write to the author or open the project on GitHub.

### Fixes

- Lyrics can be scrolled by hand while they scroll by themselves; only a pause ends the practice.
- Enter starts a new line in the lyrics, and a tap on a chord while editing places the cursor.
- Sync shows long lists of changes faster, and each device describes the changes from its own side.

## [1.1.0] - 2026-11-26

### Breaking changes

- **Android: this version does not install over 1.0.1**, because the two are signed with different keys. Share a backup
  with the takes included (Settings → Data), uninstall the old version, install this one and import the backup. A
  backup has no practice statistics: to keep them, sync with another device before you uninstall, and back afterwards.

### Features

- **Tuner** for guitar, ukulele, bass, violin or any note, in its own tab and on the lyrics page.
- **Chords** in the lyrics are found and coloured. A tap turns a chord that is really a word into text, and back.
- **Tablatures** keep their columns in a fixed-width font.
- A **Practice** checkbox on the lyrics page: untick it to scroll or record without counting the time.
- Seven more accent colors: gold, olive, azure, lilac, raspberry, coral and brown.
- Themes, accents, languages and pages change smoothly.

### Fixes

- Texts that were cut off on narrow phones fit the screen.
- The end of every page stays above the Android navigation bar.
- Interslavic texts are corrected against the dictionary.

## [1.0.1] - 2026-11-23

### Fixes

- Sharp app icons on Windows, Linux and the web.
- The app is called Hitwave Cover on its home page and in the sync texts too.

## [1.0.0] - 2026-11-23

The first version. It has no downloads: its builds came out as 1.0.1.

### Features

- A library of songs with lyrics that scroll at a speed and with a lead-in remembered for every song.
- Recording covers while the lyrics scroll, with vocal enhancement on the device and sharing as MP3.
- Practice time, a day streak, a calendar and the most practiced songs.
- Sync between devices over the local Wi‑Fi network by QR code, without an account.
- Backup of the songs, with or without the takes.
- Glass and neumorphic themes, light and dark, with a choice of accent colors.
- English and Interslavic.
