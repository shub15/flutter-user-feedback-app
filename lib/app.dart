import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'di/injection.dart';
import 'logic/auth/auth_bloc.dart';
import 'logic/auth/auth_event.dart';
import 'logic/auth/auth_state.dart';
import 'logic/export/export_bloc.dart';
import 'logic/feedback/feedback_bloc.dart';
import 'logic/feedback/feedback_event.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/user_details_screen.dart';

class FeedbackApp extends StatelessWidget {
  const FeedbackApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>()..add(const AuthStarted()),
        ),
        BlocProvider<FeedbackBloc>(create: (_) => getIt<FeedbackBloc>()),
        BlocProvider<ExportBloc>(create: (_) => getIt<ExportBloc>()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: navigatorKey,
        scrollBehavior: const _AppScrollBehavior(),
        home: const _AuthGate(),
      ),
    );
  }
}

/// Routes between splash, login, and the owner-only feedback flow.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (AuthState previous, AuthState current) =>
          previous.status != current.status,
      listener: (BuildContext context, AuthState state) {
        if (state.status != AuthStatus.authenticated) {
          FeedbackApp.navigatorKey.currentState?.popUntil(
            (Route<dynamic> route) => route.isFirst,
          );
        }
        context.read<FeedbackBloc>().add(const FeedbackReset());
      },
      builder: (BuildContext context, AuthState state) {
        final Widget screen;
        switch (state.status) {
          case AuthStatus.checking:
            screen = const SplashScreen();
          case AuthStatus.authenticated:
            screen = const UserDetailsScreen();
          case AuthStatus.unauthenticated:
            screen = const LoginScreen();
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(
            key: ValueKey<AuthStatus>(state.status),
            child: screen,
          ),
        );
      },
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
