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
        body: SafeArea(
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
                builder: (BuildContext context, BoxConstraints constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 40,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const _LoginHeader(),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 40,
                                ),
                                child: _HeroCopy(
                                  compact: constraints.maxWidth < 380,
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _LoginCard(state: state),
                                  const SizedBox(height: 18),
                                  _FooterNote(
                                    firebaseAvailable: state.firebaseAvailable,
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
            const BrandMark(size: 40),
            const SizedBox(width: 12),
            const Text(
              'echo',
              style: TextStyle(
                fontFamily: 'Manrope',
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.1,
              ),
            ),
          ],
        )
        .animate()
        .fadeIn(duration: 450.ms)
        .slideY(begin: -0.12, duration: 450.ms, curve: Curves.easeOutCubic);
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Text(
          'Collect feedback.\nKeep it local.',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: compact ? 38 : 44,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.8,
            color: Colors.white,
          ),
        )
        .animate()
        .fadeIn(delay: 100.ms, duration: 550.ms)
        .slideY(
          begin: 0.06,
          delay: 100.ms,
          duration: 550.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.state});

  final AuthState state;

  @override
  Widget build(BuildContext context) {
    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.navyLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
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
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 220.ms, duration: 550.ms)
        .slideY(
          begin: 0.05,
          delay: 220.ms,
          duration: 550.ms,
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
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: enabled
                ? () => setState(() => _pressed = false)
                : null,
            child: SizedBox(
              height: 54,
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
                color: AppColors.accentSoft,
              ),
              const SizedBox(width: 8),
              Text(
                'Preview as owner',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: Colors.white.withValues(alpha: 0.82),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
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
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.info_outline_rounded,
            size: 15,
            color: Color(0xFFFDE68A),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Firebase not configured. Use preview mode.',
              style: TextStyle(
                fontFamily: 'Manrope',
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 11,
                height: 1.4,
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
        firebaseAvailable ? 'Owner access only' : 'Preview build',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: Colors.white.withValues(alpha: 0.34),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    ).animate().fadeIn(delay: 350.ms, duration: 450.ms);
  }
}
