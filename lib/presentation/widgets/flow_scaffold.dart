import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import 'system_ui_scope.dart';

/// Common layout for the three data-entry screens.
///
/// Keeps the top bar and the bottom action anchored while the form scrolls,
/// and constrains the content width on tablets.
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    required this.topBar,
    required this.title,
    required this.subtitle,
    required this.child,
    this.step,
    this.stepLabel,
    this.bottom,
    this.leading,
    this.contentPadding = const EdgeInsets.fromLTRB(22, 18, 22, 12),
  });

  final Widget topBar;
  final String title;
  final String subtitle;
  final Widget child;
  final int? step;
  final String? stepLabel;
  final Widget? bottom;
  final Widget? leading;
  final EdgeInsets contentPadding;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return AppSystemUi(
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        resizeToAvoidBottomInset: true,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.canvasGlow),
          child: SafeArea(
            bottom: bottom == null,
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  child: topBar,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: contentPadding,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (leading != null) ...<Widget>[
                              leading!,
                              const SizedBox(height: 20),
                            ],
                            if (step != null) ...<Widget>[
                              FlowStepBar(currentStep: step!, label: stepLabel),
                              const SizedBox(height: 24),
                            ],
                            Text(
                              title,
                              style: text.displaySmall?.copyWith(
                                fontSize: 30,
                                letterSpacing: -1.1,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              subtitle,
                              style: text.bodyMedium?.copyWith(
                                color: AppColors.muted,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 26),
                            child,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (bottom != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      22,
                      10,
                      22,
                      MediaQuery.viewInsetsOf(context).bottom > 0 ? 14 : 18,
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: bottom!,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A three-segment progress readout for the feedback wizard.
class FlowStepBar extends StatelessWidget {
  const FlowStepBar({super.key, required this.currentStep, this.label});

  final int currentStep;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: List<Widget>.generate(3, (int index) {
            final bool isCurrent = index + 1 == currentStep;
            final bool isComplete = index + 1 < currentStep;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 2 ? 0 : 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.primary
                        : isComplete
                        ? AppColors.accent
                        : const Color(0xFFE1E4EF),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 11),
        Row(
          children: <Widget>[
            Text(
              'STEP $currentStep OF 3',
              style: text.labelSmall?.copyWith(
                color: AppColors.primary,
                fontSize: 10.5,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (label != null) ...<Widget>[
              const SizedBox(width: 10),
              Container(
                width: 3,
                height: 3,
                decoration: const BoxDecoration(
                  color: AppColors.muted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label!,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
