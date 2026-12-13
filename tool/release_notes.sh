#!/usr/bin/env bash
# Prints the notes of a GitHub release: the version's section of CHANGELOG.md, then a download link and a short
# install instruction for every file of the release.
#   tool/release_notes.sh 1.3.0 dist/*      (only the names of the files matter)
#   tool/release_notes.sh Unreleased        (only the section: what the next release will say)
set -euo pipefail
cd "$(dirname "$0")/.."
readonly repo="revoockv/hitwave.cover"
fail() { echo "✗ $*" >&2; exit 1; }

[[ $# -ge 1 ]] || fail "usage: tool/release_notes.sh X.Y.Z [file...]"
readonly version="$1"
shift

# The lines between this version's heading and the next one, without the blank lines around them. The wrapped lines of
# an item are joined: GitHub shows every line end in a release as a line break.
section="$(awk -v heading="## [$version]" '
  /^## / { inside = (index($0, heading) == 1); next }
  !inside || (!NF && !started) { next }
  started && /^  [^ -]/ { sub(/^ +/, " "); printf "%s", $0; next }
  { printf "%s%s", (started ? "\n" : ""), $0; started = 1 }
' CHANGELOG.md)"
[[ -n "$section" ]] || fail "CHANGELOG.md has no notes under '## [$version]'"
printf '%s\n' "$section"
[[ $# -gt 0 ]] || exit 0

printf '\n## Download and install\n\n| System | File | How to install |\n| --- | --- | --- |\n'
for path in "$@"; do
  file="${path##*/}"
  case "$file" in
    *-android-arm64-v8a.apk)   system="Android, most phones (arm64)"; how="android" ;;
    *-android-armeabi-v7a.apk) system="Android, old 32-bit phones";   how="android" ;;
    *-android-x86_64.apk)      system="Android, x86_64 devices";      how="android" ;;
    *-android.apk)             system="Android, any device";          how="android" ;;
    *-windows.zip)
      system="Windows (x64)"
      how="Unpack the whole ZIP and start \`hitwave.cover.exe\`. The build is not signed: if Windows warns, choose **More info → Run anyway**." ;;
    *-macos.zip)
      system="macOS 12 or newer"
      how="Unpack it and move **Hitwave Cover** to Applications. If macOS blocks the first start, allow it in **System Settings → Privacy & Security → Open Anyway**." ;;
    *-linux.tar.gz)
      system="Linux (x64)"
      how="\`mkdir hitwave-cover && tar -xzf $file -C hitwave-cover\`, then start \`hitwave-cover/hitwave.cover\`. Needs GTK 3 and, from 1.2.0 on, GStreamer (\`gstreamer1.0-plugins-good\`)." ;;
    *-web.zip)
      system="Web (to host yourself)"
      how="Unpack it to the root of a web server with HTTPS, open it and install it from the browser menu; to try it, run \`python3 -m http.server\` in the folder. No recording and no sync in the browser." ;;
    *) fail "no install instruction for $file: add it to tool/release_notes.sh" ;;
  esac
  [[ "$how" != android ]] || how="Open the file on the device and allow installing from this source when Android asks."
  printf '| %s | [%s](https://github.com/%s/releases/download/v%s/%s) | %s |\n' \
    "$system" "$file" "$repo" "$version" "$file" "$how"
done
