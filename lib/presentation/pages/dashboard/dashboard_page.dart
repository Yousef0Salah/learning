import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/common/star_field_bg.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Stack(children: [
        const StarFieldBg(starCount: 60),
        SafeArea(
          child: CustomScrollView(slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.bgPrimary.withOpacity(0.95),
              titleSpacing: 20,
              toolbarHeight: 60,
              title: Row(children: [
                ShaderMask(
                  shaderCallback: (b) =>
                      AppColors.primaryButtonGradient.createShader(b),
                  child: const Text('LearningGuided',
                      style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
                const Spacer(),
                IconButton(
                  icon: Stack(clipBehavior: Clip.none, children: [
                    const Icon(Icons.notifications_outlined,
                        color: AppColors.terminalGray, size: 24),
                    Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                                color: AppColors.accentRed,
                                shape: BoxShape.circle))),
                  ]),
                  onPressed: () => context.go(AppRoutes.notifications),
                ),
                GestureDetector(
                  onTap: () => context.go(AppRoutes.profile),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: AppColors.bgTertiary,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.primary, width: 1.5)),
                    child: const Icon(Icons.person,
                        color: AppColors.primary, size: 20),
                  ),
                ),
              ]),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                  delegate: SliverChildListDelegate([
                _buildTerminalLines(),
                const SizedBox(height: 20),
                _buildGreetingCard(context),
                const SizedBox(height: 20),
                _buildStatsRow(),
                const SizedBox(height: 20),
                _sectionTitle('إجراءات سريعة', Icons.flash_on),
                const SizedBox(height: 12),
                _buildQuickActions(context),
                const SizedBox(height: 20),
                _sectionTitle('ملخص التقدم', Icons.trending_up),
                const SizedBox(height: 12),
                _buildProgressSummary(),
                const SizedBox(height: 20),
                _buildSystemStatus(),
                const SizedBox(height: 24),
              ])),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(title, style: AppTextStyles.h3),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: AppColors.borderDefault)),
      ]);

  Widget _dot(Color c) => Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle));

  Widget _buildTerminalLines() {
    final lines = [
      ('system.init --user user \$', AppColors.terminalGray),
      ('session.verified ✓ [auth]', AppColors.terminalCyan),
      (
        '0 tracks · 0 courses · 0 topics loaded ✓ [sync]',
        AppColors.terminalGray
      ),
      ('0 quizzes passed · 0 total points ✓ [total]', AppColors.terminalGray),
      ('no streak — start learning today ✓ [idle]', AppColors.terminalYellow),
      ('all systems online [done]', AppColors.terminalGreen),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderDefault)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _dot(AppColors.accentRed),
          const SizedBox(width: 5),
          _dot(AppColors.primary),
          const SizedBox(width: 5),
          _dot(AppColors.accentGreen),
          const SizedBox(width: 10),
          Text('dashboard.sh — LearningGuided',
              style: AppTextStyles.terminalSmall),
        ]),
        const SizedBox(height: 10),
        ...lines.map((l) => Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(l.$1,
                style: AppTextStyles.terminalSmall.copyWith(color: l.$2)))),
      ]),
    );
  }

  Widget _buildGreetingCard(BuildContext context) {
    final h = DateTime.now().hour;
    final greeting = h < 12
        ? 'صباح الخير'
        : h < 17
            ? 'مساء الخير'
            : 'مساء النور';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [AppColors.bgTertiary, AppColors.bgSecondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderDefault)),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(greeting,
              style: AppTextStyles.h2.copyWith(color: AppColors.primary)),
          const SizedBox(height: 4),
          Text('ابدأ رحلة التعلم اليوم', style: AppTextStyles.bodyMedium),
        ])),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.primaryGlow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderGlow)),
          child: const Icon(Icons.rocket_launch,
              color: AppColors.primary, size: 32),
        ),
      ]),
    );
  }

  Widget _buildStatsRow() {
    final stats = [
      ('مسارات', '0', Icons.layers_outlined, AppColors.terminalCyan),
      ('كورسات', '0', Icons.book_outlined, AppColors.accentGreen),
      ('دروس', '0', Icons.article_outlined, AppColors.primary),
      ('اختبارات', '0', Icons.quiz_outlined, AppColors.accentOrange),
    ];
    return Row(
      children: stats.asMap().entries.map((e) {
        final i = e.key;
        final s = e.value;
        return Expanded(
            child: Padding(
          padding: EdgeInsets.only(left: i < stats.length - 1 ? 8 : 0),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderDefault)),
            child: Column(children: [
              Icon(s.$3, color: s.$4, size: 20),
              const SizedBox(height: 6),
              Text(s.$2,
                  style: AppTextStyles.statNumber.copyWith(fontSize: 22)),
              const SizedBox(height: 2),
              Text(s.$1,
                  style: AppTextStyles.statLabel, textAlign: TextAlign.center),
            ]),
          ),
        ));
      }).toList(),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      (
        'الفريق والشات',
        'تواصل مع فريقك',
        Icons.group_outlined,
        AppColors.accentGreen,
        () => context.go(AppRoutes.team)
      ),
      (
        'المهام',
        'تابع مهامك',
        Icons.task_alt_outlined,
        AppColors.primary,
        () => context.go(AppRoutes.team)
      ),
      (
        'تقدمي',
        'راجع إنجازاتك',
        Icons.bar_chart_outlined,
        AppColors.terminalCyan,
        () => context.go(AppRoutes.progress)
      ),
    ];
    return Column(
      children: actions
          .map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: a.$5,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: AppColors.bgSecondary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderDefault)),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: a.$4.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8)),
                        child: Icon(a.$3, color: a.$4, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(a.$1,
                                style: AppTextStyles.bodyLarge
                                    .copyWith(fontWeight: FontWeight.w700)),
                            Text(a.$2, style: AppTextStyles.bodySmall),
                          ])),
                      const Icon(Icons.arrow_forward_ios,
                          color: AppColors.terminalDimGray, size: 14),
                    ]),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildProgressSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderDefault)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('التقدم الإجمالي',
              style: AppTextStyles.bodyLarge
                  .copyWith(fontWeight: FontWeight.w600)),
          Text('0%',
              style: AppTextStyles.terminalMedium
                  .copyWith(color: AppColors.primary)),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: const LinearProgressIndicator(
              value: 0,
              minHeight: 6,
              backgroundColor: AppColors.bgTertiary,
              valueColor: AlwaysStoppedAnimation(AppColors.primary)),
        ),
        const SizedBox(height: 16),
        Row(children: [
          _badge(Icons.local_fire_department, '0 Day Streak',
              AppColors.accentOrange),
          const SizedBox(width: 12),
          _badge(Icons.star_outline, '0 XP', AppColors.primary),
        ]),
      ]),
    );
  }

  Widget _badge(IconData icon, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3))),
        child: Row(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: color)),
        ]),
      );

  Widget _buildSystemStatus() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderDefault)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('// system_status', style: AppTextStyles.inputLabel),
        const SizedBox(height: 8),
        Row(children: [
          Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                  color: AppColors.accentGreen, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Mission control ready. All systems nominal [DONE]',
                style: AppTextStyles.terminalSmall
                    .copyWith(color: AppColors.terminalGreen)),
          ),
        ]),
      ]),
    );
  }
}
