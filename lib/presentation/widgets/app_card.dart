import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// A soft, elevated surface used to group form fields and content.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.color = AppColors.surface,
    this.borderRadius = 24,
    this.borderColor = const Color(0xFFEDEFF6),
    this.boxShadow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double borderRadius;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? Colors.transparent),
        boxShadow:
            boxShadow ??
            <BoxShadow>[
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.05),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
      ),
      child: child,
    );
  }
}
