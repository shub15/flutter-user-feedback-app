import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Sets the system overlay colours for the screen beneath it.
///
/// Light screens (the feedback wizard) get dark status-bar icons; dark screens
/// (login, splash, thank-you) get light icons so the clock stays legible.
class AppSystemUi extends StatelessWidget {
  const AppSystemUi({super.key, required this.child, this.onDark = false});

  final Widget child;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: onDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: onDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: onDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: child,
    );
  }
}
