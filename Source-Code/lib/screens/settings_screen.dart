import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_colors.dart';
import '../theme/lexivo_spacing.dart';
import '../widgets/lexivo_logo.dart';
import '../widgets/responsive_layout.dart';
import 'learning_history_screen.dart';
import 'onboarding_screen.dart';
import 'profile_screen.dart';
import 'splash_screen.dart';

/// Application settings screen covering account settings, theme selection,
/// notification preferences, sound controls, study goal, data, and about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.service,
    required this.authService,
  });

  final LexiconService service;
  final AuthService authService;

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will return to the Lexivo sign-in screen. Your lexicon stays ready for when you return.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      authService.signOut();
    }
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final result = await showDialog<AuthResult>(
      context: context,
      builder: (_) => _ChangePasswordDialog(authService: authService),
    );

    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? 'Password updated successfully.'
                : (result.errorMessage ?? 'Unable to update password.'),
          ),
        ),
      );
    }
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: service.settings.reminderTime,
    );
    if (picked != null && context.mounted) {
      service.setReminderTime(picked);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Daily reminder set for ${service.settings.formattedReminderTime}.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset lexicon?'),
        content: const Text(
          'This restores the starter vocabulary from assets/data/words.json '
          'and resets today\'s review count.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await service.resetToSeed();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lexicon restored to starter words.')),
        );
      }
    }
  }

  Widget _sectionLabel(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.primary,
        letterSpacing: 1.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([service, authService]),
      builder: (context, _) {
        final settings = service.settings;
        final user = authService.currentUser;
        final volumePercent = (settings.soundVolume * 100).round();

        return ResponsiveContent(
          maxWidth: LexivoBreakpoints.maxReadingWidth,
          child: ListView(
            padding: const EdgeInsets.all(LexivoSpacing.md),
            children: [
              // 1. Account Settings
              if (user != null) ...[
                _sectionLabel(context, 'ACCOUNT'),
                const SizedBox(height: LexivoSpacing.xs),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: LexivoSpacing.md,
                          vertical: LexivoSpacing.xs,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          foregroundColor: scheme.onPrimaryContainer,
                          child: Text(user.initials),
                        ),
                        title: Text(user.displayName),
                        subtitle: Text(
                          user.isGuest ? 'Guest session' : user.email,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProfileScreen(
                              service: service,
                              authService: authService,
                            ),
                          ),
                        ),
                      ),
                      if (!user.isGuest) ...[
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.lock_reset_outlined),
                          title: const Text('Change password'),
                          subtitle: const Text('Update your account password'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showChangePasswordDialog(context),
                        ),
                      ],
                      const Divider(),
                      ListTile(
                        leading: Icon(Icons.logout, color: scheme.error),
                        title: Text(
                          'Sign out',
                          style: TextStyle(color: scheme.error),
                        ),
                        subtitle: const Text('Return to the sign-in screen'),
                        onTap: () => _confirmSignOut(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xl),
              ],

              // 2. Theme Selection & Appearance
              _sectionLabel(context, 'APPEARANCE'),
              const SizedBox(height: LexivoSpacing.xs),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(LexivoSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme mode',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined),
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            if (selection.isNotEmpty) {
                              service.setThemeMode(selection.first);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.lg),
                      Text(
                        'Accent color',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      Wrap(
                        spacing: LexivoSpacing.sm,
                        runSpacing: LexivoSpacing.xs,
                        children: LexivoAccent.values.map((accent) {
                          final selected = settings.accent == accent;
                          return ChoiceChip(
                            selected: selected,
                            onSelected: (_) => service.setAccent(accent),
                            avatar: CircleAvatar(
                              backgroundColor: accent.primary,
                              radius: 8,
                            ),
                            label: Text(accent.label),
                          );
                        }).toList(growable: false),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: LexivoSpacing.xl),

              // 3. Notification Preferences
              _sectionLabel(context, 'NOTIFICATIONS'),
              const SizedBox(height: LexivoSpacing.xs),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Daily reminders'),
                      subtitle: const Text('Get reminded to practice vocabulary'),
                      value: settings.dailyRemindersEnabled,
                      onChanged: service.setDailyRemindersEnabled,
                    ),
                    const Divider(),
                    ListTile(
                      enabled: settings.dailyRemindersEnabled,
                      leading: const Icon(Icons.schedule_outlined),
                      title: const Text('Reminder time'),
                      subtitle: Text(
                        settings.dailyRemindersEnabled
                            ? settings.formattedReminderTime
                            : 'Reminders are turned off',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: settings.dailyRemindersEnabled
                          ? () => _pickReminderTime(context)
                          : null,
                    ),
                    const Divider(),
                    SwitchListTile(
                      secondary: const Icon(Icons.local_fire_department_outlined),
                      title: const Text('Streak & quiz alerts'),
                      subtitle: const Text(
                        'Celebrate streaks and daily challenge nudges',
                      ),
                      value: settings.streakAlertsEnabled,
                      onChanged: service.setStreakAlertsEnabled,
                    ),
                    const Divider(),
                    SwitchListTile(
                      secondary: const Icon(Icons.summarize_outlined),
                      title: const Text('Weekly summary'),
                      subtitle: const Text('Recap words learned each week'),
                      value: settings.weeklySummaryEnabled,
                      onChanged: service.setWeeklySummaryEnabled,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LexivoSpacing.xl),

              // 4. Sound Controls
              _sectionLabel(context, 'SOUND CONTROLS'),
              const SizedBox(height: LexivoSpacing.xs),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.volume_up_outlined),
                      title: const Text('Sound effects'),
                      subtitle: const Text('Feedback tones for quizzes & cards'),
                      value: settings.soundEffectsEnabled,
                      onChanged: service.setSoundEffectsEnabled,
                    ),
                    const Divider(),
                    SwitchListTile(
                      secondary: const Icon(Icons.record_voice_over_outlined),
                      title: const Text('Auto-play pronunciation'),
                      subtitle: const Text(
                        'Speak words when opening flashcards or details',
                      ),
                      value: settings.autoPronounceEnabled,
                      onChanged: service.setAutoPronounceEnabled,
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        LexivoSpacing.md,
                        LexivoSpacing.sm,
                        LexivoSpacing.md,
                        LexivoSpacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Playback volume',
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                '$volumePercent%',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: settings.soundVolume,
                            onChanged: (settings.soundEffectsEnabled ||
                                    settings.autoPronounceEnabled)
                                ? service.setSoundVolume
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LexivoSpacing.xl),

              // 5. Study Goal
              _sectionLabel(context, 'STUDY GOAL'),
              const SizedBox(height: LexivoSpacing.xs),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: LexivoSpacing.md,
                    vertical: LexivoSpacing.xs,
                  ),
                  title: const Text('Daily review target'),
                  subtitle: Text(
                    '${settings.dailyGoal} words per day · '
                    '${service.reviewedToday} reviewed today',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Decrease daily goal',
                        onPressed: settings.dailyGoal > 1
                            ? () => service.setDailyGoal(settings.dailyGoal - 1)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '${settings.dailyGoal}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Increase daily goal',
                        onPressed: settings.dailyGoal < 50
                            ? () => service.setDailyGoal(settings.dailyGoal + 1)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: LexivoSpacing.xl),

              // 6. Data
              _sectionLabel(context, 'DATA'),
              const SizedBox(height: LexivoSpacing.xs),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: LexivoSpacing.md,
                        vertical: LexivoSpacing.xxs,
                      ),
                      leading: const Icon(Icons.history),
                      title: const Text('Learning history'),
                      subtitle: Text(
                        '${service.learningHistory.length} recorded '
                        '${service.learningHistory.length == 1 ? 'activity' : 'activities'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              LearningHistoryScreen(service: service),
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: LexivoSpacing.md,
                        vertical: LexivoSpacing.xxs,
                      ),
                      leading: const Icon(Icons.restart_alt),
                      title: const Text('Reset starter lexicon'),
                      subtitle: Text(
                        'Reload ${LexiconService.seedAssetPath} '
                        '(${service.totalCount} words currently loaded)',
                      ),
                      onTap: () => _confirmReset(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LexivoSpacing.xl),

              // 7. About
              _sectionLabel(context, 'ABOUT'),
              const SizedBox(height: LexivoSpacing.xs),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: LexivoSpacing.md,
                        vertical: LexivoSpacing.xxs,
                      ),
                      leading: const Icon(Icons.auto_awesome_outlined),
                      title: const Text('Preview splash screen'),
                      subtitle: const Text(
                        'Replay the animated Lexivo intro screen',
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          fullscreenDialog: true,
                          builder: (routeContext) => SplashScreen(
                            statusText: 'Preview mode',
                            onClose: () => Navigator.of(routeContext).pop(),
                          ),
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: LexivoSpacing.md,
                        vertical: LexivoSpacing.xxs,
                      ),
                      leading: const Icon(Icons.explore_outlined),
                      title: const Text('View onboarding'),
                      subtitle: const Text(
                        'Walk through Lexivo\'s vocabulary features',
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          fullscreenDialog: true,
                          builder: (routeContext) => OnboardingScreen(
                            onFinish: () => Navigator.of(routeContext).pop(),
                          ),
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: LexivoSpacing.md,
                        vertical: LexivoSpacing.xxs,
                      ),
                      leading: const LexivoLogo(size: 36, showShadow: false),
                      title: const Text('Lexivo'),
                      subtitle: const Text(
                        'Version 1.0.0 · Modular vocabulary trainer',
                      ),
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'Lexivo',
                        applicationVersion: '1.0.0',
                        applicationIcon:
                            const LexivoLogo(size: 48, showShadow: false),
                        children: const [
                          Text(
                            'Lexivo helps you collect, organize, and master '
                            'vocabulary with interactive flashcards and clean '
                            'progress tracking.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LexivoSpacing.lg),
            ],
          ),
        );
      },
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.authService});

  final AuthService authService;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final result = widget.authService.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );
    if (result.success) {
      Navigator.of(context).pop(result);
    } else {
      setState(() => _error = result.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change password'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) ...[
                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.sm),
              ],
              TextFormField(
                controller: _currentController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Current password',
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Show passwords' : 'Hide passwords',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: AuthService.validatePassword,
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _newController,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'New password',
                ),
                validator: AuthService.validatePassword,
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _confirmController,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'Confirm new password',
                ),
                validator: (value) => AuthService.validateConfirmPassword(
                  value,
                  _newController.text,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Update'),
        ),
      ],
    );
  }
}
