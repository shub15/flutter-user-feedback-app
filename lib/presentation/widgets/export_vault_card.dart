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
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.folder_copy_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Saved reports',
                  style: text.titleSmall?.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  count == 0 ? 'Nothing yet' : reports,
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
            backgroundColor: AppColors.fieldFill,
            foregroundColor: AppColors.primary,
            borderColor: AppColors.border,
          ),
        ],
      ),
    );
  }
}
