import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Labelled text field with the app's form styling.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.autofillHints,
    this.enabled = true,
    this.helperText,
    this.isOptional = false,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final String? helperText;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              label,
              style: text.labelMedium?.copyWith(
                color: AppColors.inkSoft,
                fontSize: 12.5,
                letterSpacing: 0.2,
              ),
            ),
            if (isOptional) ...<Widget>[
              const SizedBox(width: 6),
              Text(
                'OPTIONAL',
                style: text.labelSmall?.copyWith(
                  color: AppColors.muted,
                  fontSize: 9.5,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          validator: validator,
          maxLines: maxLines,
          maxLength: maxLength,
          onChanged: onChanged,
          autofillHints: autofillHints,
          style: text.bodyLarge?.copyWith(
            color: AppColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            helperStyle: text.bodySmall?.copyWith(
              color: AppColors.muted,
              fontSize: 12,
            ),
            counterStyle: text.labelSmall?.copyWith(
              color: AppColors.muted,
              fontSize: 11,
            ),
            prefixIcon: prefixIcon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: Icon(prefixIcon, size: 19, color: AppColors.muted),
                  ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            alignLabelWithHint: maxLines > 1,
          ),
        ),
      ],
    );
  }
}
