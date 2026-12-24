import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
class SystemBars extends StatelessWidget {
  final Widget child;
  const SystemBars({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService.instance,
      builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(value: systemBarStyle(), child: child!),
      child: child,
    );
  }
}
