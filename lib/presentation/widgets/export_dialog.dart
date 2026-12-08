import 'package:flutter/services.dart';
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
    barrierColor: AppColors.ink.withValues(alpha: 0.56),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => ExportDialog(owner: owner),
    transitionBuilder: (_, Animation<double> animation, _, Widget child) {
      final CurvedAnimation curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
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
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fingerprint_rounded,
              color: AppColors.primary,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          exporting ? 'Exporting' : 'Confirm it’s you',
          textAlign: TextAlign.center,
          style: text.headlineSmall?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 6),
        Text(
          exporting
              ? 'Writing ${state.count} ${state.count == 1 ? 'report' : 'reports'} to Downloads.'
              : 'Unlock with biometrics or your device PIN.',
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: AppColors.muted, height: 1.5),
        ),
        const SizedBox(height: 22),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: const LinearProgressIndicator(minHeight: 4),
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
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.success,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Export complete',
          textAlign: TextAlign.center,
          style: text.headlineSmall?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 6),
        Text(
          'CSV saved to Downloads.',
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        AppCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 14,
          color: AppColors.fieldFill,
          borderColor: AppColors.border,
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.folder_open_rounded,
                color: AppColors.primary,
                size: 20,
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
                    const SizedBox(height: 2),
                    Text(
                      result?.relativePath ?? 'Download/UserFeedback/Exports',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy path',
                onPressed: result == null
                    ? null
                    : () async {
                        await Clipboard.setData(
                          ClipboardData(text: result.relativePath),
                        );
                        if (!context.mounted) return;
                        showAppSnackBar(context, 'Path copied.');
                      },
                icon: const Icon(Icons.copy_rounded, size: 18),
                color: AppColors.muted,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(label: 'Done', onPressed: _close, height: 50),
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
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.dangerSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_person_outlined,
              color: AppColors.danger,
              size: 30,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Export paused',
          textAlign: TextAlign.center,
          style: text.headlineSmall?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 6),
        Text(
          state.errorMessage ??
              'The export could not be completed. Please try again.',
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: AppColors.muted, height: 1.5),
        ),
        const SizedBox(height: 22),
        if (canRetry) ...<Widget>[
          PrimaryButton(
            label: 'Try again',
            icon: Icons.fingerprint_rounded,
            height: 50,
            onPressed: () {
              context.read<ExportBloc>().add(
                ExportRequested(owner: widget.owner),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
        SoftButton(label: 'Close', onPressed: _close, expand: true, height: 48),
      ],
    );
  }
}
