import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../data/models/owner.dart';

/// Circular owner avatar with a graceful initials fallback.
class OwnerAvatar extends StatelessWidget {
  const OwnerAvatar({
    super.key,
    required this.owner,
    this.size = 42,
    this.showBorder = true,
  });

  final Owner owner;
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      alignment: Alignment.center,
      child: Text(
        owner.initials,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: Colors.white,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    final String? photoUrl = owner.photoUrl;
    return Container(
      width: size,
      height: size,
      padding: showBorder ? const EdgeInsets.all(2) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: showBorder ? Border.all(color: Colors.white) : null,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: photoUrl == null || photoUrl.isEmpty
            ? fallback
            : Image.network(
                photoUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
