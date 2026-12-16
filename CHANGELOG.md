# Changelog

What changed for the people who use Hitwave Cover. The notes of every
[GitHub release](https://github.com/revoockv/hitwave.cover/releases) are made from this file.

Versions follow [Semantic Versioning](https://semver.org): fixes raise the last number, features the middle one,
breaking changes the first one. Write a change under **Unreleased** in the branch that makes it, in plain words, below
`### Breaking changes`, `### Features` or `### Fixes`; `tool/release.sh` gives the section its version and date.

## [Unreleased]

## [1.4.0] - 2026-12-16

### Features

- **Hitwave Cover in the browser**: open https://revoockv.github.io/hitwave.cover/ and save it as an app (on an iPhone:
  Safari → Share → Add to Home Screen; elsewhere: Install). It opens without a network, records covers, enhances them
  and makes MP3s like the other versions, and updates itself in the background. Settings → Data shows how much space
  it takes in the browser and warns before it is full. The browser allows the microphone only on HTTPS sites.
- **Sync with any device, also without Wi‑Fi**: Sync → Show QR code asks what the other device is. With the app on the
  same Wi‑Fi everything goes through the network, covers too; with the web version, or without a shared network, one
  device shows changing QR codes and the other reads them with Scan QR code. The codes carry songs, practice and
  history; covers go by Export and Import. Reading them also works on iPhones before iOS 16.4.
- **You choose what to sync and import**: every song, cover, practice day and history entry that differs is listed for
  both devices, with a checkbox for each and one for each kind, so you can take only the statistics. What would replace
  or delete something of yours starts unticked. Long lists fold under their headings. Practice you deleted can be
  brought back from the other device.
- **Backups hold everything**: the practice statistics and the history go with the songs and covers, so one file moves
  everything between any two devices, the web version included. Backups of older versions still open.
- **Songbook (PDF)**: Settings → Data → Songbook makes a PDF of all your songs with their chords and tabs, each song
  from a new page, after contents whose lines jump to the songs. Chords stay over their words and the tabs keep their
  columns. Songs in any language print: scripts the PDF fonts lack (Chinese, Arabic, Hindi…) are drawn by your device.
- **Takes in FLAC**: lossless, so the sound is exactly the same, and about half the size of WAV, which makes backups,
  sync and the web version lighter. Your older takes are converted in the background, each checked sample by sample
  before its WAV is deleted. A device with an older version of the app still gets WAV when it syncs.
- **Finer scroll speed**: shown in pixels per second, from 1 to 40, and every step of the slider changes it. The fastest
  speed is twice what it was; songs keep their saved speed.

### Fixes

- Sync no longer offers deleted practice again and again without bringing it back.
- The lyrics scroll at the same speed on slow and fast devices.
- In Interslavic the sort by name is called A–Z, as in English, and more words were checked against the dictionary.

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
