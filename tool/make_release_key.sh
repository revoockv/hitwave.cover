#!/usr/bin/env bash
# Makes the key that signs every Android release, once. Android installs an update only when it is signed with the
# same key, so keep the folder it prints in a safe place (a password manager, a backup): a lost key cannot be made again.
#   tool/make_release_key.sh
#
# The key and its password stay in ~/.hitwave-cover, outside the repository, and are never printed.
# android/key.properties (ignored by git) points the builds on this computer at them; CI takes them from the secrets
# ANDROID_KEYSTORE_BASE64 and ANDROID_KEYSTORE_PASSWORD of the GitHub repository.
set -euo pipefail
cd "$(dirname "$0")/.."

readonly folder="$HOME/.hitwave-cover"
readonly keystore="$folder/release.jks"
readonly password_file="$folder/password.txt"
readonly encoded="$folder/release.jks.base64"
readonly alias="hitwave-cover"
readonly studio="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"

fail() { echo "✗ $*" >&2; exit 1; }

# macOS has a keytool that only says that Java is missing; Android Studio brings a real one.
keytool="keytool"
[[ -x "$studio" ]] && keytool="$studio"

umask 077
mkdir -p "$folder"
if [[ -e "$keystore" ]]; then
  [[ -s "$password_file" ]] || fail "$keystore exists, but $password_file does not"
  echo "▸ the key exists already and stays as it is"
else
  openssl rand -hex 24 | tr -d '\n' > "$password_file"
  "$keytool" -genkeypair -keystore "$keystore" -storetype PKCS12 -alias "$alias" -keyalg RSA -keysize 4096 \
    -validity 36500 -dname "CN=Hitwave Cover" -storepass:file "$password_file" \
    || { rm -f "$keystore" "$password_file"; fail "the key could not be made"; }
fi

base64 < "$keystore" | tr -d '\n' > "$encoded"
cat > android/key.properties <<EOF
storeFile=$keystore
storePassword=$(cat "$password_file")
keyAlias=$alias
EOF

cat <<EOF
✓ The key is in $folder. Back this folder up.

Now give it to CI: https://github.com/revoockv/hitwave.cover/settings/secrets/actions → New repository secret
  ANDROID_KEYSTORE_BASE64    copy the value:  pbcopy < $encoded
  ANDROID_KEYSTORE_PASSWORD  copy the value:  pbcopy < $password_file
EOF
