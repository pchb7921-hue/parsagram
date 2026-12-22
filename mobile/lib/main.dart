import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/l10n.dart';
import 'core/theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/auth_screen.dart';
import 'features/home/home_screen.dart';
import 'features/profile/profile_screen.dart';

void main() => runApp(const ProviderScope(child: ParsagramApp()));

final routerProvider = Provider<GoRouter>((ref) {
  final changes = ValueNotifier(0);
  ref.listen(authProvider, (_, __) => changes.value++);
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: changes,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final at = state.matchedLocation;
      if (!auth.hasValue) return at == '/splash' ? null : '/splash';
      final guest = at == '/login' || at == '/register';
      if (auth.value == null) return guest ? null : '/login';
      return guest || at == '/splash' ? '/' : null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const AuthScreen(register: false)),
      GoRoute(path: '/register', builder: (_, __) => const AuthScreen(register: true)),
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    ],
  );
});

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: Center(
          child: ref.watch(authProvider).hasError
              ? FilledButton(
                  onPressed: () => ref.invalidate(authProvider),
                  child: Text(context.t('خطای اتصال، تلاش دوباره', 'Connection failed, retry')),
                )
              : const CircularProgressIndicator(),
        ),
      );
}

class ParsagramApp extends ConsumerWidget {
  const ParsagramApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        title: 'Parsagram',
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        locale: ref.watch(localeProvider),
        supportedLocales: const [Locale('en'), Locale('fa')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: ref.watch(routerProvider),
      );
}
