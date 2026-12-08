import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../data/models/owner.dart';
import 'app_button.dart';
import 'owner_avatar.dart';

/// Generic top bar for screens inside the feedback flow.
class FlowTopBar extends StatelessWidget {
  const FlowTopBar({
    super.key,
    this.onBack,
    this.leading,
    this.center,
    this.trailing,
  });

  final VoidCallback? onBack;
  final Widget? leading;
  final Widget? center;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final bool hasLeading = onBack != null || leading != null;
    return SizedBox(
      height: 48,
      child: Row(
        children: <Widget>[
          if (onBack != null) ...<Widget>[
            CircleIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: onBack,
              tooltip: 'Back',
            ),
            const SizedBox(width: 12),
          ],
          ?leading,
          if (hasLeading && center == null && trailing != null) const Spacer(),
          if (center != null) Expanded(child: Center(child: center!)),
          if (!hasLeading && trailing != null) const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

/// Owner identity with an overflow menu for export and sign-out.
class OwnerTopBar extends StatelessWidget {
  const OwnerTopBar({
    super.key,
    required this.owner,
    required this.onExport,
    required this.onSignOut,
  });

  final Owner owner;
  final VoidCallback onExport;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SizedBox(
      height: 52,
      child: Row(
        children: <Widget>[
          OwnerAvatar(owner: owner, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  owner.firstName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      owner.isDemo ? 'PREVIEW SESSION' : 'OWNER SESSION',
                      style: text.labelSmall?.copyWith(
                        color: AppColors.muted,
                        fontSize: 9.5,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _OwnerMenu(onExport: onExport, onSignOut: onSignOut),
        ],
      ),
    );
  }
}

class _OwnerMenu extends StatelessWidget {
  const _OwnerMenu({required this.onExport, required this.onSignOut});

  final VoidCallback onExport;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Owner menu',
      offset: const Offset(0, 52),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      elevation: 12,
      onSelected: (String value) {
        if (value == 'export') onExport();
        if (value == 'sign-out') onSignOut();
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'export',
          child: Row(
            children: <Widget>[
              Icon(Icons.download_rounded, size: 19, color: AppColors.inkSoft),
              SizedBox(width: 12),
              Text(
                'Export CSV',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'sign-out',
          child: Row(
            children: <Widget>[
              Icon(Icons.logout_rounded, size: 19, color: AppColors.danger),
              SizedBox(width: 12),
              Text(
                'Sign out',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        ),
      ],
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.more_horiz_rounded, size: 21, color: AppColors.ink),
        ),
      ),
    );
  }
}
