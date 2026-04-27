import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('تقدمي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print_outlined, color: AppColors.terminalGray),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // ── Terminal Report Window ─────────────────
          _buildTerminalReport(),
          const SizedBox(height: 20),

          // ── Stats Cards ───────────────────────────
          _buildStatsCards(),
          const SizedBox(height: 20),

          // ── Progress Bars ─────────────────────────
          _buildProgressBars(),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _dot(Color c) => Container(width: 9, height: 9,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle));

  Widget _buildTerminalReport() {
    final lines = [
      ('performance_scan.sh >', AppColors.terminalGray, null),
      ('0 assessments passed [quiz]', AppColors.terminalGray, null),
      ('Accumulated score: 0 [XP]', AppColors.terminalGray, null),
      ('0-day mission streak // COLD [STRK]', AppColors.terminalGray, null),
      ('Mission control ready. All systems nominal [DONE]', AppColors.terminalGreen, true),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderDefault)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Title bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.bgTertiary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10), topRight: Radius.circular(10))),
          child: Row(children: [
            _dot(AppColors.accentRed), const SizedBox(width: 5),
            _dot(AppColors.primary),   const SizedBox(width: 5),
            _dot(AppColors.accentGreen), const SizedBox(width: 10),
            Text('performance_report.tsx — LearningGuided',
              style: AppTextStyles.terminalSmall),
          ]),
        ),

        // Content
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // File browser (right side simulation)
            Align(
              alignment: Alignment.centerRight,
              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                _fileItem('report.tsx', true),
                _fileItem('heatmap.tsx', false),
                _fileItem('radar.tsx', false),
              ]),
            ),
            const SizedBox(height: 12),
            // Terminal output
            ...lines.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(children: [
                if (l.$3 == true) ...[
                  Container(width: 6, height: 6, margin: const EdgeInsets.only(right: 8),
                    decoration: const BoxDecoration(color: AppColors.accentGreen, shape: BoxShape.circle)),
                ] else const SizedBox(width: 14),
                Expanded(child: Text(l.$1,
                  style: AppTextStyles.terminalSmall.copyWith(color: l.$2))),
              ]),
            )),
            const SizedBox(height: 16),
            // Bottom status bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.bgTertiary, borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.borderDefault)),
              child: Row(children: [
                _statusChip('XP 0 #', AppColors.primary),
                const SizedBox(width: 8),
                _statusChip('0/0 🔥', AppColors.accentOrange),
                const Spacer(),
                Text('تقدمي', style: AppTextStyles.h2.copyWith(
                  color: AppColors.terminalWhite, fontSize: 20)),
              ]),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('0%', style: AppTextStyles.statNumber),
              Text('حالة النظام: جميع الأنظمة تعمل',
                style: AppTextStyles.terminalSmall.copyWith(color: AppColors.terminalGreen)),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _fileItem(String name, bool isActive) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: isActive ? BoxDecoration(
        color: AppColors.primaryGlow, borderRadius: BorderRadius.circular(4)) : null,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(name, style: AppTextStyles.terminalSmall.copyWith(
          color: isActive ? AppColors.primary : AppColors.terminalGray)),
        const SizedBox(width: 4),
        Icon(Icons.description_outlined,
          size: 12, color: isActive ? AppColors.primary : AppColors.terminalDimGray),
      ]),
    ),
  );

  Widget _statusChip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(4),
      border: Border.all(color: color.withOpacity(0.3))),
    child: Text(label, style: AppTextStyles.terminalSmall.copyWith(color: color)),
  );

  Widget _buildStatsCards() {
    final stats = [
      ('مسارات', '0', Icons.layers_outlined, AppColors.terminalCyan, const Color(0xFF7FDBFF)),
      ('كورسات', '0', Icons.book_outlined, AppColors.accentGreen, const Color(0xFF00FF87)),
      ('مواضيع', '0', Icons.article_outlined, AppColors.accentRed, const Color(0xFFFF4757)),
      ('كويزات', '0', Icons.quiz_outlined, AppColors.accentOrange, const Color(0xFFFF6B35)),
    ];
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: stats.map((s) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary, borderRadius: BorderRadius.circular(12),
          border: Border(top: BorderSide(color: s.$5, width: 2)),
          boxShadow: [BoxShadow(
            color: s.$4.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(s.$3, color: s.$4, size: 22),
          const Spacer(),
          Text(s.$2, style: AppTextStyles.statNumber),
          Text(s.$1, style: AppTextStyles.statLabel),
        ]),
      )).toList(),
    );
  }

  Widget _buildProgressBars() {
    final items = [
      ('المسارات المكتملة', 0.0, AppColors.terminalCyan),
      ('الكورسات المكتملة', 0.0, AppColors.accentGreen),
      ('المواضيع المشاهدة', 0.0, AppColors.primary),
      ('الاختبارات الناجحة', 0.0, AppColors.accentOrange),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDefault)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تفاصيل التقدم',
            style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(item.$1, style: AppTextStyles.bodyMedium),
                Text('${(item.$2 * 100).toInt()}%',
                  style: AppTextStyles.terminalSmall.copyWith(color: item.$3)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: item.$2, minHeight: 6,
                  backgroundColor: AppColors.bgTertiary,
                  valueColor: AlwaysStoppedAnimation(item.$3)),
              ),
            ]),
          )),
        ],
      ),
    );
  }
}
