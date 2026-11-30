import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

class HRApp extends StatelessWidget {
  const HRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anvil',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,

      // RTL by default; toggle to LTR via locale
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: const _Root(),
    );
  }
}

/// Opens the notification socket while the user is signed in, and closes it on logout.
class _LiveSession extends StatefulWidget {
  const _LiveSession();

  @override
  State<_LiveSession> createState() => _LiveSessionState();
}

class _LiveSessionState extends State<_LiveSession> {
  NotificationProvider? _notes;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final notes = context.read<NotificationProvider>();
    if (!identical(_notes, notes)) {
      _notes = notes;
      notes.start();
    }
  }

  @override
  void dispose() {
    _notes?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const HomeScreen();
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        if (auth.isLoading) return const SplashScreen();
        if (!auth.isAuthenticated) return const LoginScreen();
        return const _LiveSession();
      },
    );
  }
}
