import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/lexicon_service.dart';
import 'theme/lexivo_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LexivoApp());
}

class LexivoApp extends StatefulWidget {
  const LexivoApp({
    super.key,
    this.service,
    this.showSplash = true,
    this.showOnboarding,
    this.splashDuration = const Duration(milliseconds: 1400),
  });

  final LexiconService? service;
  final bool showSplash;

  /// If null, follows `service.settings.hasCompletedOnboarding`.
  final bool? showOnboarding;
  final Duration splashDuration;

  @override
  State<LexivoApp> createState() => _LexivoAppState();
}

class _LexivoAppState extends State<LexivoApp> {
  late final LexiconService _service;
  late final bool _ownsService;
  late bool _splashElapsed;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? LexiconService();
    _splashElapsed = !widget.showSplash;
    if (!_service.isLoaded) {
      _service.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _onSplashComplete() {
    if (!mounted) return;
    setState(() => _splashElapsed = true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final accent = _service.settings.accent;
        return MaterialApp(
          title: 'Lexivo',
          debugShowCheckedModeBanner: false,
          theme: LexivoTheme.light(accent: accent),
          darkTheme: LexivoTheme.dark(accent: accent),
          themeMode: _service.settings.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _buildRoot(),
          ),
        );
      },
    );
  }

  Widget _buildRoot() {
    final hasFatalError =
        _service.loadError != null && _service.words.isEmpty;

    if (hasFatalError) {
      return SplashScreen(
        key: const ValueKey('splash_error'),
        errorMessage: _service.loadError,
        onRetry: _service.initialize,
      );
    }

    if (!_service.isLoaded || !_splashElapsed) {
      return SplashScreen(
        key: const ValueKey('splash_loading'),
        statusText: _service.isLoaded
            ? 'Ready to learn...'
            : 'Loading your lexicon...',
        duration: widget.splashDuration,
        onComplete: _onSplashComplete,
      );
    }

    final shouldShowOnboarding =
        widget.showOnboarding ?? !_service.settings.hasCompletedOnboarding;
    if (shouldShowOnboarding) {
      return OnboardingScreen(
        key: const ValueKey('onboarding'),
        onFinish: _service.completeOnboarding,
      );
    }

    return AppShell(
      key: const ValueKey('app_shell'),
      service: _service,
    );
  }
}
