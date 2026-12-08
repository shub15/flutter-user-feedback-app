import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/auth/auth_event.dart';
import '../../logic/auth/auth_state.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/brand_mark.dart';
import '../widgets/system_ui_scope.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return AppSystemUi(
      onDark: true,
      child: Scaffold(
        backgroundColor: AppColors.navy,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: Stack(
            children: <Widget>[
              const Positioned.fill(child: _AuroraBackdrop()),
              const Positioned.fill(child: _DotTexture()),
              SafeArea(
                child: BlocConsumer<AuthBloc, AuthState>(
                  listenWhen: (AuthState previous, AuthState current) =>
                      current.errorMessage != null &&
                      current.errorMessage != previous.errorMessage,
                  listener: (BuildContext context, AuthState state) {
                    showAppSnackBar(
                      context,
                      state.errorMessage ?? 'Sign-in failed.',
                      isError: true,
                    );
                    context.read<AuthBloc>().add(const AuthErrorDismissed());
                  },
                  builder: (BuildContext context, AuthState state) {
                    return LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                16,
                                24,
                                24,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight - 40,
                                ),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 480,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        const _LoginHeader(),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 44,
                                          ),
                                          child: _HeroCopy(
                                            compact: constraints.maxWidth < 380,
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: <Widget>[
                                            _LoginCard(state: state),
                                            const SizedBox(height: 18),
                                            _FooterNote(
                                              firebaseAvailable:
                                                  state.firebaseAvailable,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
          children: <Widget>[
            const BrandMark(size: 42),
            const SizedBox(width: 12),
            const Text(
              'echo',
              style: TextStyle(
                fontFamily: 'Manrope',
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 12,
                    color: Color(0xFFBEF264),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'OWNER ONLY',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: -0.15, duration: 500.ms, curve: Curves.easeOutCubic);
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(width: 22, height: 1.5, color: AppColors.accent),
                const SizedBox(width: 10),
                Text(
                  'FEEDBACK COLLECTOR',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.accentSoft.withValues(alpha: 0.9),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: compact ? 40 : 47,
                  height: 1.04,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2.2,
                  color: Colors.white,
                ),
                children: <TextSpan>[
                  const TextSpan(text: 'Every bug\nhas a '),
                  TextSpan(
                    text: 'story.',
                    style: TextStyle(
                      foreground: Paint()
                        ..shader = const LinearGradient(
                          colors: <Color>[Color(0xFF5EEAD4), Color(0xFFBEF264)],
                        ).createShader(const Rect.fromLTWH(0, 0, 200, 80)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Capture feedback, media, and device context in one '
              'beautiful flow — then export it securely.',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14.5,
                height: 1.6,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.64),
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const <Widget>[
                _FeaturePill(icon: Icons.shield_outlined, label: 'Owner gated'),
                _FeaturePill(
                  icon: Icons.phone_android_rounded,
                  label: 'On-device',
                ),
                _FeaturePill(icon: Icons.download_rounded, label: 'CSV export'),
              ],
            ),
          ],
        )
        .animate()
        .fadeIn(delay: 120.ms, duration: 650.ms)
        .slideY(
          begin: 0.08,
          delay: 120.ms,
          duration: 650.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: Colors.white.withValues(alpha: 0.62)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.state});

  final AuthState state;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.075),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Step into the owner console',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      color: Colors.white.withValues(alpha: 0.94),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in with the Google account authorized to collect '
                    'feedback on this device.',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _GoogleButton(
                    isLoading: state.isBusy,
                    onTap: state.isBusy
                        ? null
                        : () => context.read<AuthBloc>().add(
                            const GoogleSignInRequested(),
                          ),
                  ),
                  if (!state.firebaseAvailable) ...<Widget>[
                    const SizedBox(height: 14),
                    const _ConfigNotice(),
                    const SizedBox(height: 10),
                    _DemoButton(
                      onTap: state.isBusy
                          ? null
                          : () => context.read<AuthBloc>().add(
                              const DemoSignInRequested(),
                            ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.verified_user_outlined,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Only the authenticated owner can access feedback data.',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            color: Colors.white.withValues(alpha: 0.42),
                            fontSize: 10.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 260.ms, duration: 650.ms)
        .slideY(
          begin: 0.06,
          delay: 260.ms,
          duration: 650.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _GoogleButton extends StatefulWidget {
  const _GoogleButton({required this.isLoading, required this.onTap});

  final bool isLoading;
  final VoidCallback? onTap;

  @override
  State<_GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<_GoogleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onTap != null && !widget.isLoading;
    return Semantics(
      button: true,
      label: 'Continue with Google',
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 130),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: enabled
                ? () => setState(() => _pressed = false)
                : null,
            child: SizedBox(
              height: 56,
              child: Center(
                child: widget.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          FaIcon(
                            FontAwesomeIcons.google,
                            size: 19,
                            color: Color(0xFF4285F4),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              color: AppColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoButton extends StatelessWidget {
  const _DemoButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.visibility_outlined,
                size: 15,
                color: Color(0xFFBEF264),
              ),
              const SizedBox(width: 8),
              Text(
                'Preview as demo owner',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: Colors.white.withValues(alpha: 0.82),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfigNotice extends StatelessWidget {
  const _ConfigNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.info_outline_rounded,
            size: 15,
            color: Color(0xFFFDE68A),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Firebase isn’t configured in this build. Add your credentials '
              'to enable Google Sign-In, or explore the flow in preview mode.',
              style: TextStyle(
                fontFamily: 'Manrope',
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 10.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterNote extends StatelessWidget {
  const _FooterNote({required this.firebaseAvailable});

  final bool firebaseAvailable;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        firebaseAvailable
            ? 'Protected by Firebase Authentication'
            : 'Preview build · configure Firebase for production sign-in',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: Colors.white.withValues(alpha: 0.3),
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms);
  }
}

/// Slowly drifting blurred colour fields behind the login content.
class _AuroraBackdrop extends StatefulWidget {
  const _AuroraBackdrop();

  @override
  State<_AuroraBackdrop> createState() => _AuroraBackdropState();
}

class _AuroraBackdropState extends State<_AuroraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value * math.pi * 2;
        return Stack(
          children: <Widget>[
            Positioned(
              top: -110 + math.sin(t) * 18,
              right: -70 + math.cos(t) * 22,
              child: _Orb(
                size: 300,
                color: const Color(0xFF6366F1).withValues(alpha: 0.34),
              ),
            ),
            Positioned(
              bottom: 90 + math.cos(t) * 24,
              left: -120 + math.sin(t) * 18,
              child: _Orb(
                size: 320,
                color: const Color(0xFF14B8A6).withValues(alpha: 0.16),
              ),
            ),
            Positioned(
              top: 280 + math.cos(t * 0.8) * 20,
              left: -90,
              child: _Orb(
                size: 220,
                color: const Color(0xFFA855F7).withValues(alpha: 0.16),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class _DotTexture extends StatelessWidget {
  const _DotTexture();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _DotTexturePainter()));
  }
}

class _DotTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;
    const double step = 26;
    for (double x = 20; x < size.width; x += step) {
      for (double y = 0; y < size.height * 0.45; y += step) {
        final double fade = 1 - (y / (size.height * 0.45));
        paint.color = Colors.white.withValues(alpha: 0.05 * fade);
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotTexturePainter oldDelegate) => false;
}
