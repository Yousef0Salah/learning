import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../blocs/auth/auth_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: CustomScrollView(slivers: [
        // ── Header with gradient ──────────────────────
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: AppColors.bgSecondary,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                  gradient: AppColors.profileHeaderGradient),
              child: Stack(children: [
                // Edit button
                Positioned(
                  top: 48,
                  right: 16,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.settings_outlined, size: 16),
                    label: const Text('تعديل الملف الشخصي'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.terminalWhite,
                      side: const BorderSide(color: AppColors.borderDefault),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      textStyle: AppTextStyles.bodySmall,
                    ),
                  ),
                ),
                // Avatar
                Positioned(
                  bottom: 16,
                  right: 24,
                  child: Stack(children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                          color: AppColors.bgTertiary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.borderDefault, width: 2)),
                      child: const Icon(Icons.person,
                          color: AppColors.primary, size: 40),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                            color: AppColors.accentGreen,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.bgSecondary, width: 2)),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
          title: Text('حسابي', style: AppTextStyles.h3),
        ),

        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
              delegate: SliverChildListDelegate([
            // ── Stats Cards ──────────────────────────
            _buildStatsGrid(),
            const SizedBox(height: 20),

            // ── Goals ────────────────────────────────
            _buildGoalsCard(),
            const SizedBox(height: 16),

            // ── XP & Progress ─────────────────────────
            _buildXPCard(),
            const SizedBox(height: 16),

            // ── Activity Heatmap ──────────────────────
            _buildActivityCard(),
            const SizedBox(height: 24),

            // ── Logout ────────────────────────────────
            BlocBuilder<AuthBloc, AuthState>(
              builder: (ctx, _) => OutlinedButton.icon(
                onPressed: () =>
                    ctx.read<AuthBloc>().add(AuthLogoutRequested()),
                icon: const Icon(Icons.logout,
                    color: AppColors.accentRed, size: 18),
                label: Text('تسجيل الخروج',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.accentRed)),
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.accentRed),
                    minimumSize: const Size(double.infinity, 48)),
              ),
            ),
            const SizedBox(height: 24),
          ])),
        ),
      ]),
    );
  }

  Widget _buildStatsGrid() {
    final items = [
      ('Day Streak', '0', Icons.local_fire_department, AppColors.accentOrange),
      ('الاختبارات', '0\npassed', Icons.quiz_outlined, AppColors.accentGreen),
      ('Topics Viewed', '0', Icons.visibility_outlined, AppColors.terminalCyan),
      ('Courses Done', '0/-', Icons.book_outlined, AppColors.primary),
      (
        'المسارات المسجلة',
        '0\ntracks',
        Icons.layers_outlined,
        AppColors.obj3DPurple
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: items
          .take(4)
          .map((item) => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderDefault)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.$3, color: item.$4, size: 22),
                      const Spacer(),
                      Text(item.$2,
                          style:
                              AppTextStyles.statNumber.copyWith(fontSize: 24)),
                      Expanded(
                          child: Text(item.$1, style: AppTextStyles.statLabel)),
                    ]),
              ))
          .toList(),
    );
  }

  Widget _buildGoalsCard() => _card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('GOALS', style: AppTextStyles.labelPrimary),
            const SizedBox(width: 8),
            const Icon(Icons.track_changes_outlined,
                color: AppColors.primary, size: 16),
          ]),
          const SizedBox(height: 12),
          Text('مفيش أهداف محددة لسه',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.terminalDimGray)),
        ]),
      );

  Widget _buildXPCard() => _card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('XP Earned',
                style: AppTextStyles.bodyLarge
                    .copyWith(fontWeight: FontWeight.w600)),
            const Icon(Icons.emoji_events_outlined,
                color: AppColors.primary, size: 20),
          ]),
          const SizedBox(height: 8),
          Text('0',
              style:
                  AppTextStyles.statNumber.copyWith(color: AppColors.primary)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('الإنجاز', style: AppTextStyles.bodyMedium),
            const Icon(Icons.trending_up,
                color: AppColors.accentGreen, size: 20),
          ]),
          const SizedBox(height: 4),
          Text('0%',
              style: AppTextStyles.bodyLarge
                  .copyWith(color: AppColors.accentGreen)),
        ]),
      );

  Widget _buildActivityCard() {
    return _card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Activity',
              style: AppTextStyles.bodyLarge
                  .copyWith(fontWeight: FontWeight.w600)),
          Row(children: [
            _heatDot(AppColors.accentGreen, 'More'),
            const SizedBox(width: 4),
            ...[0.2, 0.4, 0.7, 1.0].map((o) => Padding(
                padding: const EdgeInsets.only(right: 3),
                child: _heatDot(AppColors.accentGreen.withOpacity(o), ''))),
            const SizedBox(width: 4),
            Text('less', style: AppTextStyles.bodySmall),
          ]),
        ]),
        const SizedBox(height: 16),
        // Simple heatmap grid
        _buildHeatmap(),
      ]),
    );
  }

  Widget _buildHeatmap() {
    return SizedBox(
      height: 80,
      child: Row(
        children: List.generate(
            52,
            (week) => Expanded(
                  child: Column(
                    children: List.generate(7, (day) {
                      final hasActivity = (week * 7 + day) % 7 == 0;
                      return Expanded(
                          child: Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: hasActivity
                              ? AppColors.accentGreen.withOpacity(0.6)
                              : AppColors.bgTertiary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ));
                    }),
                  ),
                )),
      ),
    );
  }

  Widget _heatDot(Color color, String label) => Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.only(right: 2),
        decoration:
            BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
      );

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderDefault)),
        child: child,
      );
}
