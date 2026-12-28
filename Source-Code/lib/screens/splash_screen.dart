import 'package:flutter/material.dart';

import '../theme/lexivo_spacing.dart';
import '../widgets/lexivo_logo.dart';

/// Animated Lexivo splash screen shown during initialization (or replayed
/// from Settings). Supports smooth entrance, pulsing loading bar, and error retry.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.statusText = 'Loading your lexicon...',
    this.errorMessage,
    this.onRetry,
    this.onClose,
    this.duration = const Duration(milliseconds: 1400),
    this.onComplete,
  });

  final String statusText;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onClose;
  final Duration duration;
  final VoidCallback? onComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _loaderController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleOpacity;
  late final Animation<double> _footerOpacity;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _loaderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.28, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _titleOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.28, 0.8, curve: Curves.easeOut),
    );
    _footerOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeIn),
    );

    _introController.forward();

    if (widget.onComplete != null) {
      Future<void>.delayed(widget.duration, () {
        if (!mounted || _completed || widget.errorMessage != null) return;
        _completed = true;
        widget.onComplete?.call();
      });
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasError = widget.errorMessage != null;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Soft ambient backdrop gradient.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.surface,
                  Color.lerp(scheme.surface, scheme.primaryContainer, 0.42)!,
                  Color.lerp(scheme.surface, scheme.secondaryContainer, 0.25)!,
                ],
              ),
            ),
          ),
          // Ambient glowing accent circles.
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.tertiary.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(LexivoSpacing.xl),
              child: Column(
                children: [
                  if (widget.onClose != null)
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton.filledTonal(
                        tooltip: 'Close preview',
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.close),
                      ),
                    )
                  else
                    const SizedBox(height: LexivoSpacing.xl),
                  const Spacer(),
                  FadeTransition(
                    opacity: _logoOpacity,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: const LexivoLogo(size: 98),
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.lg),
                  FadeTransition(
                    opacity: _titleOpacity,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Lexivo',
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontSize: 40,
                              letterSpacing: -1.1,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                          Text(
                            'Master words. Effortlessly.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  FadeTransition(
                    opacity: _footerOpacity,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: hasError
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: scheme.error,
                                  size: 32,
                                ),
                                const SizedBox(height: LexivoSpacing.xs),
                                Text(
                                  widget.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.error,
                                  ),
                                ),
                                if (widget.onRetry != null) ...[
                                  const SizedBox(height: LexivoSpacing.md),
                                  FilledButton.icon(
                                    onPressed: widget.onRetry,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Retry'),
                                  ),
                                ],
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _SmoothLoadingBar(controller: _loaderController),
                                const SizedBox(height: LexivoSpacing.sm),
                                Text(
                                  widget.statusText,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.lg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmoothLoadingBar extends StatelessWidget {
  const _SmoothLoadingBar({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(controller.value);
        final alignmentX = -1.0 + (2.0 * t);

        return Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.7),
            borderRadius: LexivoRadii.pillAll,
          ),
          clipBehavior: Clip.antiAlias,
          child: Align(
            alignment: Alignment(alignmentX, 0),
            child: FractionallySizedBox(
              widthFactor: 0.42,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: LexivoRadii.pillAll,
                  gradient: LinearGradient(
                    colors: [
                      scheme.primary,
                      scheme.tertiary,
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
