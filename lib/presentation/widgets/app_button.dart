import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Primary call-to-action with a subtle press animation and gradient surface.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
    this.expand = true,
    this.gradient = AppColors.primaryGradient,
    this.height = 58,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final String? loadingLabel;
  final bool expand;
  final Gradient gradient;
  final double height;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (!_enabled) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(18);

    final Widget button = AnimatedScale(
      scale: _pressed ? 0.975 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: _enabled ? 1 : 0.55,
        duration: const Duration(milliseconds: 180),
        child: Container(
          height: widget.height,
          width: widget.expand ? double.infinity : null,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: radius,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _enabled ? widget.onPressed : null,
                onTapDown: (_) => _setPressed(true),
                onTapUp: (_) => _setPressed(false),
                onTapCancel: () => _setPressed(false),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: widget.isLoading
                        ? Row(
                            key: const ValueKey<String>('loading'),
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                widget.loadingLabel ?? 'Please wait…',
                                style: const TextStyle(
                                  fontFamily: 'Manrope',
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            key: const ValueKey<String>('label'),
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              if (widget.icon != null) ...<Widget>[
                                Icon(
                                  widget.icon,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                              ],
                              Text(
                                widget.label,
                                style: const TextStyle(
                                  fontFamily: 'Manrope',
                                  color: Colors.white,
                                  fontSize: 16,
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
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: widget.expand
          ? button
          : IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120),
                child: button,
              ),
            ),
    );
  }
}

/// Secondary button used for lower-emphasis actions.
class SoftButton extends StatefulWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.backgroundColor = Colors.white,
    this.foregroundColor = AppColors.ink,
    this.borderColor = AppColors.border,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
  final double height;

  @override
  State<SoftButton> createState() => _SoftButtonState();
}

class _SoftButtonState extends State<SoftButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(16);
    final bool enabled = widget.onPressed != null;

    final Widget button = AnimatedScale(
      scale: _pressed ? 0.975 : 1,
      duration: const Duration(milliseconds: 130),
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.5,
        duration: const Duration(milliseconds: 160),
        child: Container(
          height: widget.height,
          width: widget.expand ? double.infinity : null,
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: radius,
            border: Border.all(color: widget.borderColor),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onPressed,
                onTapDown: enabled
                    ? (_) => setState(() => _pressed = true)
                    : null,
                onTapUp: enabled
                    ? (_) => setState(() => _pressed = false)
                    : null,
                onTapCancel: enabled
                    ? () => setState(() => _pressed = false)
                    : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (widget.icon != null) ...<Widget>[
                        Icon(
                          widget.icon,
                          size: 19,
                          color: widget.foregroundColor,
                        ),
                        const SizedBox(width: 9),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          color: widget.foregroundColor,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: widget.expand
          ? button
          : IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 96),
                child: button,
              ),
            ),
    );
  }
}

/// Compact circular icon button used in top bars and media tiles.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.size = 44,
    this.backgroundColor = Colors.white,
    this.iconColor = AppColors.ink,
    this.borderColor = AppColors.border,
    this.iconSize = 20,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final Color borderColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Widget child = Material(
      color: backgroundColor,
      shape: CircleBorder(side: BorderSide(color: borderColor)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: iconColor),
        ),
      ),
    );

    if (tooltip == null) return child;
    return Tooltip(message: tooltip!, child: child);
  }
}
