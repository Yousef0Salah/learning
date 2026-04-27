// ═══════════════════════════════════════════════════════
//  Main Shell — Bottom Navigation
// ═══════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../blocs/notification/notification_bloc.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'الرئيسية',
      route: AppRoutes.dashboard,
    ),
    _NavItem(
      icon: Icons.trending_up_outlined,
      activeIcon: Icons.trending_up,
      label: 'تقدمي',
      route: AppRoutes.progress,
    ),
    _NavItem(
      icon: Icons.group_outlined,
      activeIcon: Icons.group,
      label: 'الفريق',
      route: AppRoutes.team,
    ),
    _NavItem(
      icon: Icons.notifications_outlined,
      activeIcon: Icons.notifications,
      label: 'الإشعارات',
      route: AppRoutes.notifications,
    ),
    _NavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'حسابي',
      route: AppRoutes.profile,
    ),
  ];

  void _onTap(int index) {
    context.go(_navItems[index].route);
  }

  int _activeIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    for (int i = 0; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].route)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final activeIndex = _activeIndex(context);
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, notifState) {
        final unreadCount = notifState is NotificationLoaded
            ? notifState.unreadCount
            : 0;

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.bgSecondary,
            border: Border(
              top: BorderSide(color: AppColors.borderDefault, width: 1),
            ),
          ),
          child: SafeArea(
            child: SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_navItems.length, (i) {
                  final item = _navItems[i];
                  final isActive = activeIndex == i;
                  final showBadge = i == 3 && unreadCount > 0; // notifications tab

                  return GestureDetector(
                    onTap: () => _onTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: 60,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // ── Active Indicator Bar ────────────────
                          AnimatedContainer(
                            duration: AppConstants.shortAnimation,
                            height: 2,
                            width: isActive ? 24 : 0,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                          const SizedBox(height: 6),

                          // ── Icon with Badge ─────────────────────
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedSwitcher(
                                duration: AppConstants.shortAnimation,
                                child: Icon(
                                  isActive ? item.activeIcon : item.icon,
                                  key: ValueKey(isActive),
                                  color: isActive
                                      ? AppColors.primary
                                      : AppColors.terminalGray,
                                  size: 22,
                                ),
                              ),
                              if (showBadge)
                                Positioned(
                                  top: -4,
                                  right: -6,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: AppColors.accentRed,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Text(
                                      unreadCount > 99 ? '99+' : '$unreadCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'JetBrainsMono',
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),

                          // ── Label ───────────────────────────────
                          Text(
                            item.label,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 9,
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.terminalGray,
                              fontWeight: isActive
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}
