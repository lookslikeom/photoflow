import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/auth_screen.dart';
import 'screens/photo_detail_screen.dart';
import 'screens/main_shell.dart';
import 'state/preferences.dart';
import 'theme/app_theme.dart';

Future<PhotoFlowApp> createApp() async {
  final preferences = await SharedPreferences.getInstance();
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  if ([apiKey, appId, projectId, senderId].contains('')) {
    return PhotoFlowApp(preferences: preferences);
  }
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        projectId: projectId,
        messagingSenderId: senderId,
      ),
    );
    return PhotoFlowApp(preferences: preferences, auth: FirebaseAuth.instance);
  } on FirebaseException {
    return PhotoFlowApp(
      preferences: preferences,
      setupMessage: 'Firebase could not start. Check the Android values in app-config.json.',
    );
  }
}

class PhotoFlowApp extends StatefulWidget {
  const PhotoFlowApp({
    super.key,
    required this.preferences,
    this.auth,
    this.setupMessage = 'Add the Firebase Android values to app-config.json, then run the app again. See the README.',
  });

  final SharedPreferences preferences;
  final FirebaseAuth? auth;
  final String setupMessage;

  @override
  State<PhotoFlowApp> createState() => _PhotoFlowAppState();
}

class _PhotoFlowAppState extends State<PhotoFlowApp> {
  late final _theme = ThemePreference(widget.preferences);
  late final _authChanges = widget.auth?.authStateChanges();
  late final _splash = Future<void>.delayed(const Duration(milliseconds: 2300));

  @override
  void dispose() {
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _theme,
      builder: (context, mode, child) => MaterialApp(
        title: 'PhotoFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        onGenerateRoute: photoRoute,
        home: child,
      ),
      child: FutureBuilder<void>(
        future: _splash,
        builder: (context, timer) => StreamBuilder<User?>(
          stream: _authChanges,
          builder: (context, session) {
            final Widget page;
            if (timer.connectionState != ConnectionState.done ||
                (widget.auth != null &&
                    session.connectionState == ConnectionState.waiting)) {
              page = const _SplashScreen();
            } else if (widget.auth == null || session.hasError) {
              page = Scaffold(
                appBar: AppBar(title: const Text('PhotoFlow setup')),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      session.hasError
                          ? 'Could not restore your session. Restart PhotoFlow.'
                          : widget.setupMessage,
                    ),
                  ),
                ),
              );
            } else if (session.data case final user?) {
              page = MainShell(
                key: ValueKey(user.uid),
                user: user,
                auth: widget.auth!,
                preferences: widget.preferences,
                theme: _theme,
              );
            } else {
              page = AuthFlow(auth: widget.auth!);
            }
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: page,
            );
          },
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          builder: (context, progress, child) => Opacity(
            opacity: progress,
            child: Transform.scale(scale: 0.9 + progress * 0.1, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.camera_alt_rounded,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text('PhotoFlow', style: theme.textTheme.headlineLarge),
            ],
          ),
        ),
      ),
    );
  }
}
