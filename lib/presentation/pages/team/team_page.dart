import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';

class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('الفريق')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Team Info Card ────────────────────────
          _buildTeamCard(context),
          const SizedBox(height: 20),

          // ── Actions Row ───────────────────────────
          _buildActionRow(context),
          const SizedBox(height: 20),

          // ── Members Section ───────────────────────
          _sectionTitle('أعضاء الفريق', Icons.group_outlined),
          const SizedBox(height: 12),
          _buildMembersPlaceholder(),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(children: [
    Icon(icon, color: AppColors.primary, size: 18),
    const SizedBox(width: 8),
    Text(title, style: AppTextStyles.h3),
    const SizedBox(width: 8),
    Expanded(child: Container(height: 1, color: AppColors.borderDefault)),
  ]);

  Widget _buildTeamCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D2137), Color(0xFF0A2E1F)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppColors.bgTertiary, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.accentGreen, width: 1.5)),
            child: const Icon(Icons.group, color: AppColors.accentGreen, size: 26)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('فريق التطوير', style: AppTextStyles.h3),
            Row(children: [
              Container(width: 6, height: 6, margin: const EdgeInsets.only(right: 5),
                decoration: const BoxDecoration(color: AppColors.accentGreen, shape: BoxShape.circle)),
              Text('نشط', style: AppTextStyles.bodySmall.copyWith(color: AppColors.accentGreen)),
            ]),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primaryGlow, borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.borderGlow)),
            child: Text('ليدر', style: AppTextStyles.labelPrimary.copyWith(fontSize: 11)),
          ),
        ]),
        const SizedBox(height: 16),
        const Divider(color: AppColors.borderDefault),
        const SizedBox(height: 12),
        Row(children: [
          _teamStat('الأعضاء', '0', Icons.person_outline),
          const SizedBox(width: 20),
          _teamStat('المهام', '0', Icons.task_alt_outlined),
          const SizedBox(width: 20),
          _teamStat('المكتملة', '0', Icons.check_circle_outline),
        ]),
      ]),
    );
  }

  Widget _teamStat(String label, String value, IconData icon) => Row(children: [
    Icon(icon, color: AppColors.terminalGray, size: 16),
    const SizedBox(width: 6),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: AppTextStyles.bodyLarge.copyWith(
        fontFamily: 'JetBrainsMono', fontWeight: FontWeight.bold)),
      Text(label, style: AppTextStyles.bodySmall),
    ]),
  ]);

  Widget _buildActionRow(BuildContext context) {
    return Row(children: [
      Expanded(child: _ActionBtn(
        icon: Icons.chat_bubble_outline,
        label: 'الشات',
        color: AppColors.accentGreen,
        onTap: () => context.push(
          '${AppRoutes.team}/chat?teamId=demo&teamName=فريق التطوير'),
      )),
      const SizedBox(width: 12),
      Expanded(child: _ActionBtn(
        icon: Icons.task_alt_outlined,
        label: 'المهام',
        color: AppColors.primary,
        onTap: () => context.push('${AppRoutes.team}/tasks?teamId=demo'),
      )),
    ]);
  }

  Widget _buildMembersPlaceholder() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDefault)),
      child: Center(
        child: Column(children: [
          const Icon(Icons.people_outline, color: AppColors.terminalGray, size: 40),
          const SizedBox(height: 12),
          Text('لا يوجد أعضاء بعد', style: AppTextStyles.bodyMedium),
          const SizedBox(height: 4),
          Text('سيظهر هنا أعضاء الفريق بعد الربط بالـ API',
            style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3))),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(label, style: AppTextStyles.bodyMedium.copyWith(color: color, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}
