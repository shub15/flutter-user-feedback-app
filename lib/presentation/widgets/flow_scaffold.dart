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
    required this.child,
    this.subtitle,
    this.step,
    this.stepLabel,
    this.bottom,
    this.leading,
    this.contentPadding = const EdgeInsets.fromLTRB(22, 18, 22, 12),
  });

  final Widget topBar;
  final String title;
  final String? subtitle;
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
        body: SafeArea(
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
                            const SizedBox(height: 18),
                          ],
                          if (step != null) ...<Widget>[
                            FlowStepBar(currentStep: step!, label: stepLabel),
                            const SizedBox(height: 22),
                          ],
                          Text(
                            title,
                            style: text.displaySmall?.copyWith(
                              fontSize: 28,
                              letterSpacing: -1,
                            ),
                          ),
                          if (subtitle != null) ...<Widget>[
                            const SizedBox(height: 8),
                            Text(
                              subtitle!,
                              style: text.bodyMedium?.copyWith(
                                color: AppColors.muted,
                                height: 1.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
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
            final bool isActive = index + 1 <= currentStep;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 2 ? 0 : 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOut,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Text(
              'Step $currentStep of 3',
              style: text.labelSmall?.copyWith(
                color: AppColors.primary,
                fontSize: 11,
                letterSpacing: 0.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (label != null) ...<Widget>[
              const SizedBox(width: 8),
              Text(
                '·',
                style: text.labelSmall?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(width: 8),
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
