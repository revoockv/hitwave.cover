/// What the other device of a sync is, which decides how the data goes.
enum SyncPeerKind {
  /// The app on the same Wi‑Fi (Android, a computer): through the network, covers too.
  app,

  /// The web version, or a device without the same Wi‑Fi: through changing QR codes, without covers.
  codes,
}
