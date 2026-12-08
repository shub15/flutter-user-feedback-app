import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../widgets/brand_mark.dart';
import '../widgets/system_ui_scope.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSystemUi(
      onDark: true,
      child: Scaffold(
        backgroundColor: AppColors.navy,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const BrandMark(size: 68)
                  .animate()
                  .scale(
                    begin: const Offset(0.85, 0.85),
                    end: const Offset(1, 1),
                    duration: 500.ms,
                    curve: Curves.easeOutCubic,
                  )
                  .fadeIn(duration: 350.ms),
              const SizedBox(height: 22),
              const Text(
                'echo',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.4,
                ),
              ).animate().fadeIn(delay: 120.ms, duration: 450.ms),
              const SizedBox(height: 8),
              Text(
                'Opening the vault…',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(delay: 220.ms, duration: 450.ms),
              const SizedBox(height: 30),
              SizedBox(
                width: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    color: AppColors.accent,
                  ),
                ),
              ).animate().fadeIn(delay: 320.ms),
            ],
          ),
        ),
      ),
    );
  }
}
