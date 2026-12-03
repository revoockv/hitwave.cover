/// Where the user can reach or support the author of the app.
enum SupportLink {
  /// A letter to the author.
  email(_emailAddress),

  /// The page of the project, where one can read about it and support it.
  project(_projectAddress);

  static const String _emailAddress = 'revoockv@gmail.com';
  static const String _projectAddress = 'github.com/revoockv/hitwave.cover';

  /// The email address or the page (without `https://`).
  final String address;

  /// Creates a link to [address].
  const SupportLink(this.address);
}
