// ═══════════════════════════════════════════════════════
//  LearningGuided — Main Entry Point
// ═══════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/services/storage_service.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/chat/chat_bloc.dart';
import 'presentation/blocs/task/task_bloc.dart';
import 'presentation/blocs/notification/notification_bloc.dart';
import 'presentation/blocs/progress/progress_bloc.dart';
import 'presentation/navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Init services ──────────────────────────────────
  await StorageService.init();

  // ── Force portrait mode ────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Status & nav bar style ─────────────────────────
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0D1117),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const LearningGuidedApp());
}

class LearningGuidedApp extends StatelessWidget {
  const LearningGuidedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // ── Global BLoCs (always alive) ─────────────────
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc()..add(AuthCheckRequested()),
        ),
        BlocProvider<NotificationBloc>(
          create: (_) => NotificationBloc(),
        ),

        // ── Feature BLoCs (created lazily on first use) ──
        BlocProvider<ProgressBloc>(
          create: (_) => ProgressBloc(),
          lazy: true,
        ),
        BlocProvider<ChatBloc>(
          create: (_) => ChatBloc(),
          lazy: true,
        ),
        BlocProvider<TaskBloc>(
          create: (_) => TaskBloc(),
          lazy: true,
        ),
      ],
      child: Builder(
        builder: (context) {
          // Load notifications after auth is ready
          context.read<AuthBloc>().stream.listen((state) {
            if (state is AuthAuthenticated) {
              context.read<NotificationBloc>().add(NotificationLoadRequested());
              context
                  .read<ProgressBloc>()
                  .add(ProgressLoadRequested(state.user.id));
            }
          });

          final router = AppRouter.router(context);
          return MaterialApp.router(
            title: 'LearningGuided',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            routerConfig: router,
            // ── RTL Support ────────────────────────────────
            locale: const Locale('ar'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ar'), Locale('en')],
          );
        },
      ),
    );
  }
}
