import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// A labelled text field in the app's style.
///
/// The label stays visible above the field rather than floating into it, so it
/// is still readable at 200% text, and the help text sits below the field
/// instead of inside a tooltip.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.helpText,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.onToggleObscure,
    this.obscureToggleLabel,
    this.enabled = true,
    this.autofocus = false,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? helpText;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<String>? autofillHints;

  final bool obscureText;

  /// When given, a show/hide button appears. [obscureToggleLabel] is what a
  /// screen reader announces for it, which must say which way it will go.
  final VoidCallback? onToggleObscure;
  final String? obscureToggleLabel;

  final bool enabled;
  final bool autofocus;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.labelLarge),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          autofocus: autofocus,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          maxLength: maxLength,
          textCapitalization: textCapitalization,
          onSubmitted: onSubmitted,
          onChanged: onChanged,
          style: context.text.bodyLarge,
          decoration: InputDecoration(
            filled: true,
            fillColor: colors.surface,
            counterText: '',
            errorText: errorText,
            // The label is drawn above the field, so it must not be repeated
            // inside it — a screen reader would otherwise read it twice.
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.field),
              borderSide: BorderSide(color: colors.track),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.field),
              borderSide: BorderSide(color: colors.track),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.field),
              borderSide: BorderSide(color: colors.ink, width: 2),
            ),
            suffixIcon: onToggleObscure == null
                ? null
                : IconButton(
                    onPressed: onToggleObscure,
                    tooltip: obscureToggleLabel,
                    icon: Icon(
                      obscureText
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
          ),
        ),
        if (helpText != null) ...[
          const SizedBox(height: 6),
          Text(
            helpText!,
            style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
        ],
      ],
    );
  }
}
