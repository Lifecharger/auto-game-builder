import 'package:app_manager_mobile/l10n/app_localizations.dart';
import 'package:app_manager_mobile/services/locale_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<String> start(List<Locale> phone, {String? stored}) async {
    SharedPreferences.setMockInitialValues({
      if (stored != null) 'locale_code': stored,
    });
    await LocaleService.instance.load(phoneLocales: phone);
    return LocaleService.instance.currentLocale.toString();
  }

  test('the first start takes the language of the phone', () async {
    expect(await start(const [Locale('it', 'IT')]), 'it');
    expect(await start(const [Locale('es', 'ES')]), 'es');
    expect(await start(const [Locale('es', 'MX')]), 'es_419');
    expect(await start(const [Locale('pt', 'BR')]), 'pt_BR');
    expect(await start(const [Locale('pt', 'PT')]), 'pt_PT');
    expect(await start(const [Locale('zh', 'TW')]), 'zh_TW');
  });

  test('a language the app does not have opens in English', () async {
    expect(await start(const [Locale('sv', 'SE')]), 'en');
    expect(await start(const []), 'en');
    const simplified = Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hans',
      countryCode: 'CN',
    );
    expect(await start(const [simplified]), 'en');
    // The phone's second language counts before English does.
    expect(await start(const [Locale('sv'), Locale('de', 'DE')]), 'de');
  });

  test('an earlier choice is kept, whatever the phone speaks', () async {
    expect(await start(const [Locale('ar')], stored: 'tr'), 'tr');
    // Up to 1.0.271 "pt" was the European Portuguese text.
    expect(await start(const [Locale('ar')], stored: 'pt'), 'pt_PT');
    expect(await start(const [Locale('fr')], stored: 'es_419'), 'es_419');
  });

  test('a new choice survives a restart', () async {
    await start(const [Locale('de')]);
    await LocaleService.instance.setLocale(const Locale('pt', 'BR'));
    await LocaleService.instance.load(phoneLocales: const [Locale('de')]);
    expect(LocaleService.instance.currentLocale, const Locale('pt', 'BR'));
  });

  testWidgets('Arabic runs right to left, every other language does not', (
    tester,
  ) async {
    for (final locale in LocaleService.supportedLocales) {
      late TextDirection direction;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: LocaleService.supportedLocales,
          home: Builder(
            builder: (context) {
              direction = Directionality.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        direction,
        locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        reason: '$locale',
      );
    }
  });
}
