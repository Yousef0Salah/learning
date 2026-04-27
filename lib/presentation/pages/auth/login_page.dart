// ═══════════════════════════════════════════════════════
//  Login Page — Terminal Sci-Fi Style
// ═══════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/terminal_input.dart';
import '../../widgets/common/star_field_bg.dart';
// Navigation is handled by GoRouter's refreshListenable — no manual context.go needed

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePass = true;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(AuthLoginRequested(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        // Navigation is automatic via GoRouter refreshListenable
        // Only handle error display here
        if (state is AuthError) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.accentRed,
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Stack(children: [
          const StarFieldBg(),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 60),
                      _buildHeader(),
                      const SizedBox(height: 48),
                      TerminalInput(
                        controller: _emailCtrl,
                        label: 'EMAIL_ADDRESS',
                        hint: 'user@domain.com',
                        prefix: '> ',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'البريد مطلوب';
                          if (!v.contains('@')) return 'بريد غير صحيح';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TerminalInput(
                        controller: _passwordCtrl,
                        label: 'PASSWORD',
                        hint: '••••••••',
                        prefix: '> ',
                        obscureText: _obscurePass,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePass
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.terminalGray,
                            size: 20,
                          ),
                          onPressed: () => setState(
                              () => _obscurePass = !_obscurePass),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'كلمة المرور مطلوبة';
                          if (v.length < 6) return 'على الأقل 6 أحرف';
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (ctx, state) => AppButton(
                          label: state is AuthLoading
                              ? 'جارٍ التحقق...'
                              : 'تسجيل الدخول',
                          onPressed:
                              state is AuthLoading ? null : _onLogin,
                          isLoading: state is AuthLoading,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(children: [
                        const Expanded(
                            child:
                                Divider(color: AppColors.borderDefault)),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          child:
                              Text('أو', style: AppTextStyles.bodySmall),
                        ),
                        const Expanded(
                            child:
                                Divider(color: AppColors.borderDefault)),
                      ]),
                      const SizedBox(height: 24),
                      Center(
                        child: GestureDetector(
                          onTap: () => context.push(AppRoutes.register),
                          child: RichText(
                            text: TextSpan(
                              style: AppTextStyles.bodyMedium,
                              children: [
                                const TextSpan(text: 'ليس لديك حساب؟ '),
                                TextSpan(
                                  text: 'إنشاء حساب جديد',
                                  style:
                                      AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      _buildSystemStatus(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          _dot(AppColors.accentRed),
          const SizedBox(width: 6),
          _dot(AppColors.primary),
          const SizedBox(width: 6),
          _dot(AppColors.accentGreen),
          const SizedBox(width: 12),
          Text('auth.sh — LearningGuided', style: AppTextStyles.terminalSmall),
        ]),
        const SizedBox(height: 24),
        ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.primaryButtonGradient.createShader(bounds),
          child: const Text(
            'LearningGuided',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('system.init --user user \$',
            style: AppTextStyles.terminalSmall
                .copyWith(color: AppColors.terminalGray)),
        const SizedBox(height: 3),
        Text('session.verify ✓ [auth]',
            style: AppTextStyles.terminalSmall
                .copyWith(color: AppColors.terminalCyan)),
        const SizedBox(height: 3),
        Text('awaiting credentials...',
            style: AppTextStyles.terminalSmall
                .copyWith(color: AppColors.terminalGreen)),
      ],
    );
  }

  Widget _buildSystemStatus() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                  color: AppColors.accentGreen, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text('all systems online [done]',
              style: AppTextStyles.terminalSmall
                  .copyWith(color: AppColors.terminalGreen)),
        ]),
        const SizedBox(height: 4),
        Text('mission control ready. All systems nominal [DONE]',
            style: AppTextStyles.terminalSmall),
      ]),
    );
  }

  Widget _dot(Color color) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
