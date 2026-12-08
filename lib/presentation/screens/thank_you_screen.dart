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
    final int mediaCount = entry?.media.length ?? 0;

    return AppSystemUi(
      onDark: true,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (!didPop) _finish();
        },
        child: Scaffold(
          backgroundColor: AppColors.navy,
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: AppColors.thankYouGradient,
            ),
            child: Stack(
              children: <Widget>[
                const Positioned.fill(child: _ThankYouBackdrop()),
                SafeArea(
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
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF5EEAD4),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'REPORT SAVED',
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        color: Colors.white.withValues(
                                          alpha: 0.6,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(duration: 500.ms),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const AnimatedCheck(size: 108),
                                  const SizedBox(height: 8),
                                  Text(
                                        'Thank you${name.isEmpty ? '' : ', ${Formatters.firstName(name)}'}!',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontFamily: 'Manrope',
                                          color: Colors.white,
                                          fontSize: 36,
                                          height: 1.1,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -1.5,
                                        ),
                                      )
                                      .animate()
                                      .fadeIn(delay: 250.ms, duration: 650.ms)
                                      .slideY(
                                        begin: 0.06,
                                        delay: 250.ms,
                                        duration: 650.ms,
                                        curve: Curves.easeOutCubic,
                                      ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Your feedback is safely stored on this '
                                    'device. The owner can now export it, '
                                    'protected by biometrics.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      color: Colors.white.withValues(
                                        alpha: 0.62,
                                      ),
                                      fontSize: 14,
                                      height: 1.55,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ).animate().fadeIn(
                                    delay: 400.ms,
                                    duration: 600.ms,
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: <Widget>[
                                          const _SuccessPill(
                                            icon: Icons.save_outlined,
                                            label: 'Saved locally',
                                          ),
                                          _SuccessPill(
                                            icon: Icons.attach_file_rounded,
                                            label: mediaCount == 0
                                                ? 'No media attached'
                                                : '$mediaCount '
                                                      '${mediaCount == 1 ? 'file' : 'files'} attached',
                                          ),
                                          const _SuccessPill(
                                            icon: Icons.ios_share_rounded,
                                            label: 'Ready to export',
                                          ),
                                        ],
                                      )
                                      .animate()
                                      .fadeIn(delay: 550.ms, duration: 600.ms)
                                      .slideY(
                                        begin: 0.08,
                                        delay: 550.ms,
                                        duration: 600.ms,
                                      ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 34),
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
              ],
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
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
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
                        color: Color(0xFFBEF264),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Returning to a new feedback form in ${seconds}s',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 11.5,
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
                      color: const Color(0xFF5EEAD4),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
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
                              'Add another feedback now',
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
        .fadeIn(delay: 700.ms, duration: 600.ms)
        .slideY(begin: 0.08, delay: 700.ms, duration: 600.ms);
  }
}

class _SuccessPill extends StatelessWidget {
  const _SuccessPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.075),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: const Color(0xFF5EEAD4)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThankYouBackdrop extends StatelessWidget {
  const _ThankYouBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -100,
            right: -90,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    const Color(0xFF6366F1).withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -100,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    const Color(0xFF14B8A6).withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(top: 160, left: 20, child: _Spark(size: 5, opacity: 0.4)),
          Positioned(top: 240, right: 30, child: _Spark(size: 3, opacity: 0.5)),
          Positioned(
            bottom: 260,
            right: 60,
            child: _Spark(size: 4, opacity: 0.3),
          ),
        ],
      ),
    );
  }
}

class _Spark extends StatelessWidget {
  const _Spark({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity),
            shape: BoxShape.circle,
          ),
        )
        .animate(onPlay: (AnimationController c) => c.repeat(reverse: true))
        .fadeIn(duration: 1600.ms, curve: Curves.easeInOut);
  }
}
