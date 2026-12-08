import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../data/models/owner.dart';
import '../../logic/export/export_bloc.dart';
import '../../logic/export/export_event.dart';
import '../../logic/export/export_state.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_snack_bar.dart';

Future<void> showExportDialog(BuildContext context, Owner owner) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Export feedback',
    barrierColor: AppColors.ink.withValues(alpha: 0.62),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => ExportDialog(owner: owner),
    transitionBuilder: (_, Animation<double> animation, _, Widget child) {
      final CurvedAnimation curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class ExportDialog extends StatefulWidget {
  const ExportDialog({super.key, required this.owner});

  final Owner owner;

  @override
  State<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<ExportDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ExportBloc>()
        ..add(const ExportReset())
        ..add(ExportRequested(owner: widget.owner));
    });
  }

  void _close() {
    context.read<ExportBloc>().add(const ExportReset());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: BlocBuilder<ExportBloc, ExportState>(
          builder: (BuildContext context, ExportState state) {
            return PopScope(
              canPop: !state.isBusy,
              onPopInvokedWithResult: (bool didPop, Object? result) {
                if (!didPop) return;
                context.read<ExportBloc>().add(const ExportReset());
              },
              child: Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.zero,
                child: Container(
                  width: 400,
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.85,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFEFF1F7)),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.22),
                        blurRadius: 60,
                        offset: const Offset(0, 24),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(26),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeIn,
                      child: _content(context, state),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ExportState state) {
    switch (state.status) {
      case ExportStatus.success:
        return _success(context, state);
      case ExportStatus.failure:
        return _failure(context, state);
      case ExportStatus.idle:
      case ExportStatus.authenticating:
      case ExportStatus.exporting:
        return _progress(context, state);
    }
  }

  Widget _progress(BuildContext context, ExportState state) {
    final bool exporting = state.status == ExportStatus.exporting;
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      key: const ValueKey<String>('progress'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Center(
          child:
              Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF0FF),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE0E4FF)),
                    ),
                    child: const Icon(
                      Icons.fingerprint_rounded,
                      color: AppColors.primary,
                      size: 37,
                    ),
                  )
                  .animate(onPlay: (AnimationController c) => c.repeat())
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.06, 1.06),
                    duration: 1200.ms,
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .scale(
                    begin: const Offset(1.06, 1.06),
                    end: const Offset(1, 1),
                    duration: 1200.ms,
                    curve: Curves.easeInOut,
                  ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            exporting ? 'Building your CSV' : 'Confirm it’s you',
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(fontSize: 21),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            exporting
                ? 'Writing ${state.count} ${state.count == 1 ? 'report' : 'reports'} '
                      'to Downloads. This only takes a moment.'
                : 'Unlock the feedback vault with biometrics or your device '
                      'PIN before the export begins.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: AppColors.muted,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 22),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: const LinearProgressIndicator(minHeight: 5),
        ),
        const SizedBox(height: 24),
        _StageRow(
          icon: Icons.verified_user_outlined,
          title: 'Identity verified',
          done: exporting,
          active: !exporting,
        ),
        _StageRow(
          icon: Icons.table_chart_outlined,
          title: 'CSV generated',
          done: false,
          active: exporting,
        ),
        _StageRow(
          icon: Icons.download_done_rounded,
          title: 'Saved to Downloads',
          done: false,
          active: false,
          isLast: true,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.fieldFill,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: AppColors.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'The export is scoped to your account only.',
                  style: text.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _success(BuildContext context, ExportState state) {
    final TextTheme text = Theme.of(context).textTheme;
    final result = state.result;

    return Column(
      key: const ValueKey<String>('success'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: const Icon(
              Icons.download_done_rounded,
              color: AppColors.success,
              size: 36,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'Export complete',
            style: text.headlineSmall?.copyWith(fontSize: 22),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            '${state.count} ${state.count == 1 ? 'report' : 'reports'} '
            'saved as a CSV in your Downloads folder.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: AppColors.muted,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 20),
        AppCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 16,
          boxShadow: const <BoxShadow>[],
          color: AppColors.fieldFill,
          borderColor: AppColors.border,
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.folder_open_rounded,
                color: AppColors.primary,
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      result?.fileName ?? 'feedback.csv',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(fontSize: 12.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      result?.relativePath ?? 'Download/UserFeedback/Exports',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Copy path',
                onPressed: result == null
                    ? null
                    : () async {
                        await Clipboard.setData(
                          ClipboardData(text: result.relativePath),
                        );
                        if (!context.mounted) return;
                        showAppSnackBar(context, 'Export path copied.');
                      },
                icon: const Icon(Icons.copy_rounded, size: 18),
                color: AppColors.muted,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Done',
          icon: Icons.check_rounded,
          onPressed: _close,
          height: 52,
        ),
      ],
    );
  }

  Widget _failure(BuildContext context, ExportState state) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool canRetry = state.count > 0;

    return Column(
      key: const ValueKey<String>('failure'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.dangerSoft,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: const Icon(
              Icons.lock_person_outlined,
              color: AppColors.danger,
              size: 35,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'Export paused',
            style: text.headlineSmall?.copyWith(fontSize: 22),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            state.errorMessage ??
                'The export could not be completed. Please try again.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: AppColors.muted,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (canRetry) ...<Widget>[
          PrimaryButton(
            label: 'Try again',
            icon: Icons.fingerprint_rounded,
            height: 52,
            onPressed: () {
              context.read<ExportBloc>().add(
                ExportRequested(owner: widget.owner),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
        SoftButton(label: 'Close', onPressed: _close, expand: true, height: 50),
      ],
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.icon,
    required this.title,
    required this.done,
    required this.active,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final bool done;
  final bool active;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Color color = done
        ? AppColors.success
        : active
        ? AppColors.primary
        : const Color(0xFFB6BCCF);

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: done
                    ? const Color(0xFFECFDF5)
                    : active
                    ? const Color(0xFFEEF0FF)
                    : AppColors.fieldFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                done ? Icons.check_rounded : icon,
                size: 16,
                color: color,
              ),
            ),
            const SizedBox(width: 11),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: done || active ? AppColors.inkSoft : AppColors.muted,
              ),
            ),
          ],
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.only(left: 15.5, top: 3, bottom: 3),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(width: 1.5, height: 10, color: AppColors.border),
            ),
          ),
      ],
    );
  }
}
