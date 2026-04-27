import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/terminal_input.dart';
import '../../widgets/common/star_field_bg.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _formKey   = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  void _register() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(AuthRegisterRequested(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        // Navigation handled by GoRouter refreshListenable
        if (state is AuthError) {
          ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text(state.message), backgroundColor: AppColors.accentRed));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Stack(children: [
          const StarFieldBg(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(key: _formKey, child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),
                  Row(children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.terminalGray),
                      onPressed: () => context.pop()),
                  ]),
                  const SizedBox(height: 8),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.primaryButtonGradient.createShader(b),
                    child: const Text('إنشاء حساب جديد',
                      style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 24,
                        fontWeight: FontWeight.bold, color: Colors.white))),
                  const SizedBox(height: 8),
                  Text('انضم إلى رحلة تعلم البرمجة', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 32),
                  TerminalInput(controller: _nameCtrl, label: 'FULL_NAME', hint: 'الاسم الكامل',
                    prefix: '> ', validator: (v) => v == null || v.isEmpty ? 'الاسم مطلوب' : null),
                  const SizedBox(height: 16),
                  TerminalInput(controller: _emailCtrl, label: 'EMAIL_ADDRESS', hint: 'user@domain.com',
                    prefix: '> ', keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'البريد مطلوب';
                      if (!v.contains('@')) return 'بريد غير صحيح';
                      return null;
                    }),
                  const SizedBox(height: 16),
                  TerminalInput(controller: _passCtrl, label: 'PASSWORD', hint: '••••••••',
                    prefix: '> ', obscureText: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
                      if (v.length < 6) return 'على الأقل 6 أحرف';
                      return null;
                    }),
                  const SizedBox(height: 32),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (ctx, state) => AppButton(
                      label: state is AuthLoading ? 'جارٍ الإنشاء...' : 'إنشاء الحساب',
                      onPressed: state is AuthLoading ? null : _register,
                      isLoading: state is AuthLoading)),
                  const SizedBox(height: 24),
                  Center(child: GestureDetector(
                    onTap: () => context.pop(),
                    child: RichText(text: TextSpan(
                      style: AppTextStyles.bodyMedium,
                      children: [
                        const TextSpan(text: 'لديك حساب بالفعل؟ '),
                        TextSpan(text: 'تسجيل الدخول',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary, fontWeight: FontWeight.w700)),
                      ])))),
                  const SizedBox(height: 32),
                ],
              )),
            ),
          ),
        ]),
      ),
    );
  }
}
