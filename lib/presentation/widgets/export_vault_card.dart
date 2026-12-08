import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import 'app_button.dart';

/// Compact summary of locally collected feedback with the export entry point.
class ExportVaultCard extends StatelessWidget {
  const ExportVaultCard({
    super.key,
    required this.count,
    required this.onExport,
  });

  final int count;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String reports = count == 1 ? '1 report' : '$count reports';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFEEF0FF), Color(0xFFF8F7FF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDFE2FF)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE4E6FF)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.folder_copy_rounded,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Feedback vault',
                  style: text.titleSmall?.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  count == 0
                      ? 'Nothing collected yet'
                      : '$reports · downloads require biometrics',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SoftButton(
            label: 'Export',
            icon: Icons.ios_share_rounded,
            onPressed: count == 0 ? null : onExport,
            height: 40,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
            borderColor: const Color(0xFFDDE0FF),
          ),
        ],
      ),
    );
  }
}
