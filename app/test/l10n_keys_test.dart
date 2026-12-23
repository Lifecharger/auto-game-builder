import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:app_manager_mobile/services/locale_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every text the app shows comes from the ARB bundle, and every language the
/// app ships carries every key - a key missing from one language would fall
/// back to English there without anyone noticing.
void main() {
  Map<String, dynamic> arb(String code) =>
      jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
          as Map<String, dynamic>;

  Iterable<String> textKeys(Map<String, dynamic> bundle) =>
      bundle.keys.where((k) => !k.startsWith('@'));

  final en = arb('en');

  // app_pt is Brazilian Portuguese and app_zh Traditional Chinese: gen-l10n
  // wants a plain file for each language that has a regional one.
  String fileOf(Locale locale) => switch (locale.toString()) {
        'pt_BR' => 'pt',
        'zh_TW' => 'zh',
        final name => name,
      };
  final codes = LocaleService.supportedLocales.map(fileOf).toList();

  test('the app ships the 20 languages of the studio', () {
    expect(LocaleService.supportedLocales.map((l) => l.toString()).toSet(), {
      'en', 'es', 'es_419', 'pt_BR', 'pt_PT', 'fr', 'de', 'it', 'ja', 'ko', //
      'ru', 'tr', 'ar', 'hi', 'id', 'zh_TW', 'pl', 'nl', 'vi', 'th',
    });
    expect(codes.toSet(), hasLength(20));
  });

  test('the keys of the tabs, the banner, the errors and Buckets exist', () {
    const fixed = [
      'navDelivery',
      'navBuckets',
      'deliveryModeTooltip',
      'apiKeyRefusedBanner',
      'errOffline',
      'errTimeout',
      'errGatewayTimeout',
      'errGateway',
      'errServer',
      'errUnauthorized',
      'errNotFound',
      'errRateLimited',
      'errTooLarge',
      'errRejected',
      'errBadResponse',
      'errUnknown',
    ];
    final buckets = textKeys(en).where((k) => k.startsWith('buckets')).toList();
    expect(buckets.length, greaterThanOrEqualTo(60));
    for (final code in codes) {
      final bundle = arb(code);
      for (final key in [...fixed, ...buckets]) {
        final value = bundle[key];
        expect(value, isA<String>(), reason: '$key is missing in $code');
        expect((value as String).trim(), isNotEmpty,
            reason: '$key is empty in $code');
      }
    }
  });

  test('every language carries every key of the English bundle', () {
    final wanted = textKeys(en).toSet();
    for (final code in codes) {
      final have = textKeys(arb(code)).toSet();
      expect(wanted.difference(have), isEmpty,
          reason: 'keys missing in $code');
      expect(have.difference(wanted), isEmpty,
          reason: 'keys in $code that English does not have');
    }
  });

  test('every text is used by the app', () {
    final code = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    final used = RegExp(r'\.\s*(\w+)')
        .allMatches(code)
        .map((m) => m.group(1)!)
        .toSet();
    expect(textKeys(en).toSet().difference(used), isEmpty);
  });

  test('a plural text keeps its count and has an "other" form', () {
    for (final key in textKeys(en)) {
      if (!(en[key] as String).contains('plural,')) continue;
      for (final code in codes) {
        final text = arb(code)[key] as String;
        expect(text, startsWith('{count, plural,'), reason: '$key in $code');
        expect(text, contains('other{'), reason: '$key in $code');
      }
    }
  });

  test('a translation keeps the placeholders of the English text', () {
    final placeholder = RegExp(r'\{(\w+)\}');
    Set<String> names(String text) =>
        placeholder.allMatches(text).map((m) => m.group(1)!).toSet();
    for (final key in textKeys(en)) {
      final value = en[key];
      if (value is! String || value.contains('plural,')) continue;
      for (final code in codes) {
        expect(names(arb(code)[key] as String), names(value),
            reason: '$key in $code');
      }
    }
  });

  test('the new texts are really translated, not copied from English', () {
    const sample = [
      'errOffline',
      'errUnauthorized',
      'apiKeyRefusedBanner',
      'bucketsDeleteWarning',
      'bucketsEmptyFolder',
      'deliverySavePublish',
    ];
    for (final code in codes.where((c) => c != 'en')) {
      final bundle = arb(code);
      for (final key in sample) {
        expect(bundle[key], isNot(en[key]), reason: '$key in $code');
      }
    }
  });
}
