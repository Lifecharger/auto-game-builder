import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/lifecharger_intro.dart';
import '../services/theme_service.dart';
import '../theme.dart';

/// Status and navigation bar for the active colour theme.
///
/// Contrast enforcement is off: with it Android lays a light grey veil over
/// the navigation buttons. From Android 15 on the bar is always see-through,
/// so the page behind it gives the colour.
SystemUiOverlayStyle systemBarStyle() {
  final icons =
      AppColors.activePalette.brightness == Brightness.dark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    statusBarBrightness: AppColors.activePalette.brightness,
    systemNavigationBarColor: AppColors.bgSidebar,
    systemNavigationBarDividerColor: AppColors.bgSidebar,
    systemNavigationBarIconBrightness: icons,
    systemNavigationBarContrastEnforced: false,
  );
}

/// Keeps [systemBarStyle] on every page below it, also after a theme change.
/// While the start [intro] runs, the bars fit its dark [introColor] instead,
/// whatever the theme.
class SystemBars extends StatelessWidget {
  final Widget child;
  final LifechargerIntroController? intro;
  final Color? introColor;
  const SystemBars({super.key, required this.child, this.intro, this.introColor});

  SystemUiOverlayStyle _style() {
    if (intro == null || intro!.finished) return systemBarStyle();
    return systemBarStyle().copyWith(
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: introColor,
      systemNavigationBarDividerColor: introColor,
      systemNavigationBarIconBrightness: Brightness.light,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([ThemeService.instance, intro]),
      builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(value: _style(), child: child!),
      child: child,
    );
  }
}
