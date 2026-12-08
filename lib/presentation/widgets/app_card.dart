import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// A flat surface used to group form fields and content.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = AppColors.surface,
    this.borderRadius = 20,
    this.borderColor = AppColors.border,
    this.boxShadow = const <BoxShadow>[],
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double borderRadius;
  final Color? borderColor;
  final List<BoxShadow> boxShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? Colors.transparent),
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}
