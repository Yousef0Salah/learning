// ═══════════════════════════════════════════════════════
//  TerminalInput — Styled Text Field
// ═══════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class TerminalInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String prefix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final FocusNode? focusNode;

  const TerminalInput({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.prefix = '',
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
    this.validator,
    this.maxLines = 1,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Label ──────────────────────────────────────
        Row(children: [
          const Text('// ', style: AppTextStyles.terminalSmall),
          Text(label, style: AppTextStyles.inputLabel),
        ]),
        const SizedBox(height: 6),

        // ── Input Field ────────────────────────────────
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: obscureText ? 1 : maxLines,
          validator: validator,
          onChanged: onChanged,
          onTap: onTap,
          readOnly: readOnly,
          focusNode: focusNode,
          style: AppTextStyles.inputText.copyWith(
            fontFamily: 'JetBrainsMono',
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.inputHint.copyWith(
              fontFamily: 'JetBrainsMono',
              fontSize: 13,
            ),
            prefixText: prefix,
            prefixStyle: AppTextStyles.inputText.copyWith(
              color: AppColors.terminalGreen,
              fontFamily: 'JetBrainsMono',
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: AppColors.bgTertiary,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderDefault),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderDefault),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.accentRed),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.accentRed, width: 1.5),
            ),
            errorStyle: AppTextStyles.bodySmall
                .copyWith(color: AppColors.accentRed),
          ),
        ),
      ],
    );
  }
}
