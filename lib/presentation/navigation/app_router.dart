// ═══════════════════════════════════════════════════════
//  LearningGuided — App Router (GoRouter)
// ═══════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../pages/auth/splash_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/dashboard/dashboard_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/progress/progress_page.dart';
import '../pages/team/team_page.dart';
import '../pages/chat/chat_page.dart';
import '../pages/tasks/tasks_page.dart';
import '../pages/tasks/task_detail_page.dart';
import '../pages/notifications/notifications_page.dart';
import 'main_shell.dart';
import '../../core/constants/app_constants.dart';

/// Makes GoRouter re-evaluate redirect() every time the BLoC emits a new state
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class AppRouter {
  static final _rootNavigatorKey  = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(BuildContext context) {
    final authBloc = context.read<AuthBloc>();

    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: AppRoutes.splash,
      // ── Key fix: re-run redirect on every AuthBloc emission ──
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (ctx, state) {
        final authState = authBloc.state;
        final isAuth       = authState is AuthAuthenticated;
        final isLoading    = authState is AuthLoading || authState is AuthInitial;
        final isOnAuthPage = state.matchedLocation == AppRoutes.login ||
            state.matchedLocation == AppRoutes.register ||
            state.matchedLocation == AppRoutes.splash;

        // Stay on splash while checking token
        if (isLoading) return AppRoutes.splash;
        if (!isAuth && !isOnAuthPage) return AppRoutes.login;
        if (isAuth && isOnAuthPage)   return AppRoutes.dashboard;
        return null;
      },
      routes: [
        // ── Auth Routes ──────────────────────────────────
        GoRoute(
          path: AppRoutes.splash,
          builder: (ctx, state) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (ctx, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (ctx, state) => const RegisterPage(),
        ),

        // ── Main Shell (Bottom Nav) ──────────────────────
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (ctx, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.dashboard,
              builder: (ctx, state) => const DashboardPage(),
            ),
            GoRoute(
              path: AppRoutes.profile,
              builder: (ctx, state) => const ProfilePage(),
            ),
            GoRoute(
              path: AppRoutes.progress,
              builder: (ctx, state) => const ProgressPage(),
            ),
            GoRoute(
              path: AppRoutes.team,
              builder: (ctx, state) => const TeamPage(),
              routes: [
                GoRoute(
                  path: 'chat',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (ctx, state) {
                    final teamId = state.uri.queryParameters['teamId'] ?? '';
                    final teamName = state.uri.queryParameters['teamName'] ?? 'الفريق';
                    return ChatPage(teamId: teamId, teamName: teamName);
                  },
                ),
                GoRoute(
                  path: 'tasks',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (ctx, state) {
                    final teamId = state.uri.queryParameters['teamId'] ?? '';
                    return TasksPage(teamId: teamId);
                  },
                  routes: [
                    GoRoute(
                      path: ':taskId',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (ctx, state) => TaskDetailPage(
                        taskId: state.pathParameters['taskId']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              path: AppRoutes.notifications,
              builder: (ctx, state) => const NotificationsPage(),
            ),
          ],
        ),
      ],
    );
  }
}
