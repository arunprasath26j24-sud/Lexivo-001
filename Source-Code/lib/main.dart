import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'services/lexicon_service.dart';
import 'theme/lexivo_spacing.dart';
import 'theme/lexivo_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LexivoApp());
}

class LexivoApp extends StatefulWidget {
  const LexivoApp({
    super.key,
    this.service,
  });

  final LexiconService? service;

  @override
  State<LexivoApp> createState() => _LexivoAppState();
}

class _LexivoAppState extends State<LexivoApp> {
  late final LexiconService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? LexiconService();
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
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    if (!_service.isLoaded) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: LexivoSpacing.md),
              Text('Loading Lexivo...'),
            ],
          ),
        ),
      );
    }

    if (_service.loadError != null && _service.words.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: LexivoSpacing.sm),
                Text(
                  _service.loadError!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: LexivoSpacing.md),
                FilledButton.icon(
                  onPressed: _service.initialize,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppShell(service: _service);
  }
}
