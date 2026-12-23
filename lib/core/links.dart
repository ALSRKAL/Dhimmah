/// The links that leave the app.
///
/// Kept in one place so the URL the settings screen opens and the URL a test
/// asserts are the same string, and so the next link has somewhere to go that
/// is not a widget file.
///
/// All open in whatever app handles the link — the browser, never an in-app
/// webview — which is also why the app itself still needs no internet
/// permission: the request belongs to the browser, not to Dhimmah.
abstract final class AppLinks {
  const AppLinks._();

  /// The privacy policy, served by GitHub Pages from the repository's `docs/`.
  /// The same URL the Play listing carries.
  static final Uri privacyPolicy = Uri.parse(
    'https://alsrkal.github.io/Dhimmah/privacy/',
  );

  static const String _playListing =
      'https://play.google.com/store/apps/details?id=com.dhimmah.dhimmah';

  /// The app's page on Google Play, for someone who already has the app and is
  /// going there to rate it.
  static final Uri playListing = Uri.parse(_playListing);

  /// The same page, as printed at the end of a statement or a receipt.
  ///
  /// The two tags are what Play Console counts installs by. They say which
  /// *kind* of link was followed and nothing else: the address is the same in
  /// every document, so it carries nothing about who made it or who it is for.
  static final Uri playListingFromDocument = Uri.parse(
    '$_playListing&utm_source=statement&utm_campaign=app',
  );

  /// The same page, as sent by the "share the app" row.
  static final Uri playListingFromShare = Uri.parse(
    '$_playListing&utm_source=share&utm_campaign=app',
  );
}
