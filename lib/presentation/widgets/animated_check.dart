import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Celebratory check mark with expanding rings.
class AnimatedCheck extends StatelessWidget {
  const AnimatedCheck({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.7,
      height: size * 1.7,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
              )
              .animate(onPlay: (AnimationController c) => c.repeat())
              .scale(
                begin: const Offset(0.7, 0.7),
                end: const Offset(1.4, 1.4),
                duration: 2600.ms,
                curve: Curves.easeOutCubic,
              )
              .fadeOut(duration: 2600.ms, curve: Curves.easeOut),
          Container(
                width: size * 0.86,
                height: size * 0.86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFF34D399), Color(0xFF14B8A6)],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.45),
                      blurRadius: 46,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 64,
                ),
              )
              .animate()
              .scale(
                begin: const Offset(0.3, 0.3),
                end: const Offset(1, 1),
                duration: 800.ms,
                curve: Curves.elasticOut,
              )
              .fadeIn(duration: 200.ms),
        ],
      ),
    );
  }
}
