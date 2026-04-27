// ═══════════════════════════════════════════════════════
//  AppButton — Primary & Secondary Buttons
// ═══════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

enum AppButtonVariant { primary, secondary, danger, ghost }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? icon;
  final double? width;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.width,
    this.height = 50,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: _buildButton(),
    );
  }

  Widget _buildButton() {
    switch (variant) {
      case AppButtonVariant.primary:
        return _PrimaryButton(
            label: label, onPressed: onPressed, isLoading: isLoading, icon: icon);
      case AppButtonVariant.secondary:
        return _SecondaryButton(
            label: label, onPressed: onPressed, isLoading: isLoading, icon: icon);
      case AppButtonVariant.danger:
        return _DangerButton(
            label: label, onPressed: onPressed, isLoading: isLoading, icon: icon);
      case AppButtonVariant.ghost:
        return _GhostButton(
            label: label, onPressed: onPressed, isLoading: isLoading, icon: icon);
    }
  }
}

// ── Primary (Yellow) ──────────────────────────────────
class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  const _PrimaryButton(
      {required this.label, required this.onPressed, required this.isLoading, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: onPressed != null
            ? AppColors.primaryButtonGradient
            : null,
        color: onPressed == null ? AppColors.bgTertiary : null,
        borderRadius: BorderRadius.circular(8),
        boxShadow: onPressed != null
            ? [BoxShadow(color: AppColors.primaryGlow, blurRadius: 12, offset: const Offset(0, 4))]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          splashColor: AppColors.primaryDark.withOpacity(0.3),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.bgPrimary, strokeWidth: 2),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: AppColors.bgPrimary, size: 18),
                        const SizedBox(width: 8),
                      ],
                      Text(label, style: AppTextStyles.buttonPrimary),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Secondary (Outlined) ──────────────────────────────
class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  const _SecondaryButton(
      {required this.label, required this.onPressed, required this.isLoading, this.icon});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.borderDefault),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: isLoading
          ? const SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(color: AppColors.terminalWhite, strokeWidth: 2))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Text(label, style: AppTextStyles.buttonSecondary),
            ]),
    );
  }
}

// ── Danger (Red) ──────────────────────────────────────
class _DangerButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  const _DangerButton(
      {required this.label, required this.onPressed, required this.isLoading, this.icon});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentRed,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: isLoading
          ? const SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Text(label, style: AppTextStyles.buttonSecondary),
            ]),
    );
  }
}

// ── Ghost (Text only) ─────────────────────────────────
class _GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  const _GhostButton(
      {required this.label, required this.onPressed, required this.isLoading, this.icon});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
        Text(label, style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.terminalGray)),
      ]),
    );
  }
}
