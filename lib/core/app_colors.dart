import 'package:material_ui/material_ui.dart';

/// Centralised palette for the Echo Feedback design system.
class AppColors {
  const AppColors._();

  static const Color canvas = Color(0xFFF4F5FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF0B1020);
  static const Color inkSoft = Color(0xFF334155);
  static const Color muted = Color(0xFF69718A);
  static const Color border = Color(0xFFE6E8F0);
  static const Color fieldFill = Color(0xFFF8F9FC);

  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryDark = Color(0xFF3730A3);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color accent = Color(0xFF14B8A6);
  static const Color accentSoft = Color(0xFFCCFBF1);

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0xFFFEE2E2);

  static const Color navy = Color(0xFF0B1020);
  static const Color navyLight = Color(0xFF171C36);
  static const Color indigoNight = Color(0xFF1E1B4B);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF6366F1), Color(0xFF4F46E5)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF0B1020), Color(0xFF1E1B4B), Color(0xFF312E81)],
    stops: <double>[0, 0.55, 1],
  );

  static const LinearGradient thankYouGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF0F172A), Color(0xFF312E81), Color(0xFF0F766E)],
    stops: <double>[0, 0.6, 1],
  );

  static const LinearGradient canvasGlow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFFEEF0FF), Color(0xFFF4F5FA), Color(0xFFF4F5FA)],
    stops: <double>[0, 0.35, 1],
  );
}
