import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_manager_mobile/utils/store_policy.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('iOS: no Play links, no GitHub link', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(StorePolicy.isIOS, isTrue);
    expect(StorePolicy.showPlayStoreLinks, isFalse);
    expect(StorePolicy.showGitHubLink, isFalse);
  });

  test('Android keeps the Play and GitHub links', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(StorePolicy.showPlayStoreLinks, isTrue);
    expect(StorePolicy.showGitHubLink, isTrue);
  });

  test('donate button never falls back to a store page or website', () {
    final src = File('lib/screens/settings_screen.dart').readAsStringSync();
    expect(src.contains('play.google.com'), isFalse);
    expect(src.contains('launchUrl'), isFalse);
    expect(src.contains('storeNotAvailable'), isTrue);
  });
}
