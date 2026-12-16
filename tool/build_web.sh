#!/usr/bin/env bash
# Builds the web version that installs and opens without a network.
#   tool/build_web.sh [flutter build web options, e.g. --base-href /cover/]
# Nothing comes from a CDN (except the fonts of rare symbols, which the browser keeps after the first use), and the
# service worker gets the list of the files with their hashes. The result is in build/web.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

flutter build web --release --no-web-resources-cdn "$@"
# Enhances the takes and makes the MP3s beside the page (see lib/audio_worker.dart).
dart compile js -O2 --no-source-maps -o build/web/audio_worker.js lib/audio_worker.dart
rm -f build/web/audio_worker.js.deps

python3 - build/web <<'PY'
import base64, hashlib, json, pathlib, sys

root = pathlib.Path(sys.argv[1])
worker = root / "service_worker.js"
placeholder = "{/*FILES*/}"
# Flutter's own service worker is switched off; these renderers are not used by this build.
unused_names = {"service_worker.js", "flutter_service_worker.js", "flutter.js"}
unused_renderers = ("canvaskit/skwasm", "canvaskit/wimp", "canvaskit/webparagraph/", "canvaskit/experimental")

files = {}
size = 0
for path in sorted(root.rglob("*")):
    name = path.relative_to(root).as_posix()
    if not path.is_file() or path.name.startswith(".") or name in unused_names or name.startswith(unused_renderers):
        continue
    if path.suffix in {".symbols", ".map"}:
        continue
    data = path.read_bytes()
    size += len(data)
    files[name] = "sha256-" + base64.b64encode(hashlib.sha256(data).digest()).decode()

text = worker.read_text()
if text.count(placeholder) != 1:
    sys.exit(f"{worker}: no place for the list of files")
worker.write_text(text.replace(placeholder, json.dumps(files, indent=2)))
print(f"✓ offline: {len(files)} files, {size / 1e6:.1f} MB before compression")
PY
