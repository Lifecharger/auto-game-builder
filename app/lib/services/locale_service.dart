import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's language: the one chosen in Settings, else the phone's, else
/// English.
class LocaleService extends ChangeNotifier {
  LocaleService._();
  static final LocaleService instance = LocaleService._();

  static const String _prefsKey = 'locale_code';
  static const Locale defaultLocale = Locale('en');

  /// Every shipped language with its own name, in the order of the picker.
  static final Map<Locale, String> _names = <Locale, String>{
    const Locale('en'): 'English',
    const Locale('de'): 'Deutsch',
    const Locale('es'): 'Español (España)',
    const Locale('es', '419'): 'Español (Latinoamérica)',
    const Locale('fr'): 'Français',
    const Locale('it'): 'Italiano',
    const Locale('pt', 'BR'): 'Português (Brasil)',
    const Locale('pt', 'PT'): 'Português (Portugal)',
    const Locale('nl'): 'Nederlands',
    const Locale('pl'): 'Polski',
    const Locale('ru'): 'Русский',
    const Locale('tr'): 'Türkçe',
    const Locale('ar'): 'العربية',
    const Locale('hi'): 'हिन्दी',
    const Locale('id'): 'Bahasa Indonesia',
    const Locale('vi'): 'Tiếng Việt',
    const Locale('th'): 'ไทย',
    const Locale('ja'): '日本語',
    const Locale('ko'): '한국어',
    const Locale('zh', 'TW'): '繁體中文',
  };

  static final List<Locale> supportedLocales = List.unmodifiable(_names.keys);

  static String nameOf(Locale locale) => _names[locale]!;

  Locale _currentLocale = defaultLocale;
  Locale get currentLocale => _currentLocale;

  /// Reads the stored choice. Without one the app follows the phone, and
  /// nothing is stored, so a later change of the phone's language counts.
  Future<void> load({List<Locale>? phoneLocales}) async {
    final prefs = await SharedPreferences.getInstance();
    _currentLocale =
        _fromStored(prefs.getString(_prefsKey)) ??
        resolve(
          phoneLocales ?? WidgetsBinding.instance.platformDispatcher.locales,
        );
  }

  /// Up to 1.0.271 only the language was stored, and `pt` was the European
  /// Portuguese text.
  static Locale? _fromStored(String? code) {
    if (code == null) return null;
    if (code == 'pt') return const Locale('pt', 'PT');
    for (final l in supportedLocales) {
      if (l.toString() == code) return l;
    }
    return null;
  }

  /// The first of the phone's languages the app has, else English.
  static Locale resolve(List<Locale> phoneLocales) {
    for (final phone in phoneLocales) {
      final match = _match(phone);
      if (match != null) return match;
    }
    return defaultLocale;
  }

  static Locale? _match(Locale phone) {
    final country = phone.countryCode;
    switch (phone.languageCode) {
      case 'es':
        const spain = {null, '', 'ES', 'EA', 'IC'};
        return spain.contains(country)
            ? const Locale('es')
            : const Locale('es', '419');
      case 'pt':
        const brazil = {null, '', 'BR'};
        return brazil.contains(country)
            ? const Locale('pt', 'BR')
            : const Locale('pt', 'PT');
      case 'zh':
        // Only Traditional Chinese is translated; readers of Simplified
        // Chinese get their next language, or English.
        final traditional =
            phone.scriptCode == 'Hant' ||
            (phone.scriptCode != 'Hans' &&
                const {'TW', 'HK', 'MO'}.contains(country));
        return traditional ? const Locale('zh', 'TW') : null;
      default:
        final plain = Locale(phone.languageCode);
        return _names.containsKey(plain) ? plain : null;
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!_names.containsKey(locale)) return;
    // Stored even when it is what the phone uses already: now it is a choice.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.toString());
    if (locale == _currentLocale) return;
    _currentLocale = locale;
    notifyListeners();
  }
}
