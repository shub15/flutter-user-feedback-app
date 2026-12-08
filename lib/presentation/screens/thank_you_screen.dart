import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../data/models/feedback_entry.dart';
import '../../logic/feedback/feedback_bloc.dart';
import '../../logic/feedback/feedback_event.dart';
import '../widgets/animated_check.dart';
import '../widgets/system_ui_scope.dart';

class ThankYouScreen extends StatefulWidget {
  const ThankYouScreen({super.key});

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen>
    with SingleTickerProviderStateMixin {
  static const Duration _countdown = Duration(seconds: 4);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _countdown,
  )..forward();

  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) _finish();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _controller.stop();
    context.read<FeedbackBloc>().add(const FeedbackReset());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final FeedbackEntry? entry = context
        .read<FeedbackBloc>()
        .state
        .submittedEntry;
    final String name = entry?.userName ?? '';

    return AppSystemUi(
      onDark: true,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (!didPop) _finish();
        },
        child: Scaffold(
          backgroundColor: AppColors.navy,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 44,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const SizedBox(height: 12),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const AnimatedCheck(size: 104),
                            const SizedBox(height: 20),
                            Text(
                                  'Thanks${name.isEmpty ? '' : ', ${Formatters.firstName(name)}'}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Manrope',
                                    color: Colors.white,
                                    fontSize: 34,
                                    height: 1.1,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.3,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 200.ms, duration: 550.ms)
                                .slideY(
                                  begin: 0.05,
                                  delay: 200.ms,
                                  duration: 550.ms,
                                  curve: Curves.easeOutCubic,
                                ),
                            const SizedBox(height: 10),
                            Text(
                              'Saved to this device.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: _CountdownPanel(
                            controller: _controller,
                            countdown: _countdown,
                            onDone: _finish,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownPanel extends StatelessWidget {
  const _CountdownPanel({
    required this.controller,
    required this.countdown,
    required this.onDone,
  });

  final AnimationController controller;
  final Duration countdown;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.navyLight,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: AnimatedBuilder(
            animation: controller,
            builder: (BuildContext context, Widget? child) {
              final double progress = controller.value.clamp(0, 1);
              final int seconds = math.max(
                1,
                (countdown.inSeconds * (1 - progress)).ceil(),
              );
              return Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.hourglass_bottom_rounded,
                        size: 16,
                        color: AppColors.accentSoft,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Back to the form in ${seconds}s',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onDone,
                      child: const SizedBox(
                        height: 48,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.add_rounded,
                              size: 19,
                              color: AppColors.ink,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Add another',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                color: AppColors.ink,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        )
        .animate()
        .fadeIn(delay: 550.ms, duration: 500.ms)
        .slideY(begin: 0.05, delay: 550.ms, duration: 500.ms);
  }
}
