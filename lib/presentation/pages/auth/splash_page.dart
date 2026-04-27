import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../widgets/common/star_field_bg.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state is AuthAuthenticated) context.go(AppRoutes.dashboard);
        if (state is AuthUnauthenticated) context.go(AppRoutes.login);
      },
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Stack(children: [
          const StarFieldBg(starCount: 100),
          Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  // Logo container
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.bgSecondary,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderGlow, width: 1.5),
                      boxShadow: [BoxShadow(
                        color: AppColors.primaryGlow, blurRadius: 30, spreadRadius: 4)]),
                    child: const Icon(Icons.rocket_launch, color: AppColors.primary, size: 44),
                  ),
                  const SizedBox(height: 24),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.primaryButtonGradient.createShader(b),
                    child: const Text('LearningGuided',
                      style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 26,
                        fontWeight: FontWeight.bold, color: Colors.white))),
                  const SizedBox(height: 8),
                  Text('توجيه المبتدئين لتعلم البرمجة',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.terminalGray)),
                  const SizedBox(height: 48),
                  const SizedBox(width: 32, height: 32,
                    child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2.5)),
                ]),
              ),
            ),
          ),
          // Bottom version
          Positioned(
            bottom: 32, left: 0, right: 0,
            child: Text('v${AppConstants.appVersion}',
              textAlign: TextAlign.center,
              style: AppTextStyles.terminalSmall.copyWith(color: AppColors.terminalDimGray)),
          ),
        ]),
      ),
    );
  }
}
