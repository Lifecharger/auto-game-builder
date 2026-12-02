import 'package:flutter/foundation.dart';

/// What the iPhone/iPad build may show (App Store Guidelines 2.3.10, 3.1.1).
///
/// On iOS the app never links to Google Play and never links to the GitHub
/// repository (its page carries a Patreon sponsor button). Android and
/// desktop keep those links. Tests flip [debugDefaultTargetPlatformOverride].
class StorePolicy {
  StorePolicy._();

  /// True on the App Store build.
  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Links that open Google Play pages (store listing, Play Console).
  static bool get showPlayStoreLinks => !isIOS;

  /// Links to the GitHub repository.
  static bool get showGitHubLink => !isIOS;
}
