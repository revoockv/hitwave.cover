# Patched packages

## flutter_zxing

[flutter_zxing](https://github.com/khoren93/flutter_zxing) 4.0.0 (MIT, see its `LICENSE`), without its example, tests,
docs and scripts. The one change is in `lib/src/scanning/camera/camera_source_web.dart`, marked "Hitwave Cover patch":
the web camera sends its frames to the reader as bitmaps, and the reader's worker needs a 2D `OffscreenCanvas` to read
them, which Safari has only from iOS 16.4. Where it is missing, the frame's pixels are read on the page instead and sent
as pixels. Without it, older iPhones cannot read the codes of the sync.

Drop this copy and its `dependency_overrides` entry in `pubspec.yaml` once the package reads frames without
`OffscreenCanvas` itself.
