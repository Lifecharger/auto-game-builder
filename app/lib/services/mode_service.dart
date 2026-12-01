import 'package:flutter/foundation.dart';

import 'user_session.dart';

/// Uygulama modu.
///
/// `Code Mod`     : proje yonetimi (dashboard, issues, raporlar, kontrol)
/// `Delivery Mod` : sunum kurallari ve kovalar
///
/// Ayarlar her modda son sekme olarak sabit kalir. Asset Mod (yerel uretim
/// ekranlari) 2026-12-01'de uygulamadan kaldirildi; repo'daki tools/ duruyor.
/// Eski bir `asset` degeri Code Mod'a duser.
/// MainShell bu bildiriciyi dinler; ekranlar sadece [toggle] cagirir,
/// birbirlerinin state'ini tanimalarina gerek kalmaz.
class ModeService {
  ModeService._();

  static const code = 'code';
  static const delivery = 'delivery';

  static final ValueNotifier<String> mode = ValueNotifier<String>(code);

  static bool get isDelivery => mode.value == delivery;
  static bool get isCode => mode.value == code;

  static void setMode(String m) {
    if (m != code && m != delivery) m = code;
    // Delivery mode drives server-wide tools (R2, delivery rules): a member's
    // key may not use it.
    if (UserSession.instance.isMember) m = code;
    if (mode.value == m) return;
    mode.value = m;
  }
}
