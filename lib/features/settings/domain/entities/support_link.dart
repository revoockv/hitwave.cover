/// Where the user can reach or support the author of the app.
enum SupportLink {
  /// A letter to the author.
  email(_emailAddress),

  /// The page for donations.
  donation(_donationAddress);

  static const String _emailAddress = 'revoockv@gmail.com';
  static const String _donationAddress = 'donatello.to/revoockv';

  /// The email address or the page (without `https://`), as shown to the user.
  final String address;

  /// Creates a link to [address].
  const SupportLink(this.address);
}
