import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import 'learning_history_screen.dart';
import 'learning_progress_screen.dart';
import 'onboarding_screen.dart';
import 'saved_words_screen.dart';

/// User Profile screen displaying personal information, live learning
/// statistics, and working account options.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.service,
    required this.authService,
    this.onOpenPractice,
  });

  final LexiconService service;
  final AuthService authService;
  final VoidCallback? onOpenPractice;

  Future<void> _showEditProfileDialog(
    BuildContext context,
    UserProfile user,
  ) async {
    final result = await showDialog<AuthResult>(
      context: context,
      builder: (_) => _EditProfileDialog(
        user: user,
        authService: authService,
      ),
    );

    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? 'Profile updated.'
                : (result.errorMessage ?? 'Unable to update profile.'),
          ),
        ),
      );
    }
  }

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
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;

    return ListenableBuilder(
      listenable: Listenable.merge([service, authService]),
      builder: (context, _) {
        final user = authService.currentUser ??
            const UserProfile(
              email: 'guest@local',
              displayName: 'Guest Learner',
              isGuest: true,
            );
        final accuracyPercent = (service.quizAccuracy * 100).round();
        final masteryPercent = (service.masteryRate * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: const Text('User Profile'),
            actions: [
              IconButton(
                tooltip: 'Edit profile',
                onPressed: () => _showEditProfileDialog(context, user),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: ResponsiveContent(
            maxWidth: LexivoBreakpoints.maxReadingWidth,
            child: ListView(
              padding: const EdgeInsets.all(LexivoSpacing.md),
              children: [
                // 1. Personal Information Header Card
                Container(
                  padding: const EdgeInsets.all(LexivoSpacing.xl),
                  decoration: BoxDecoration(
                    borderRadius: LexivoRadii.xlAll,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primaryContainer,
                        Color.lerp(
                          scheme.primaryContainer,
                          scheme.secondaryContainer,
                          0.45,
                        )!,
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        child: Text(
                          user.initials,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      Text(
                        user.displayName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.isGuest ? 'Guest session' : user.email,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.xs),
                      Chip(
                        avatar: Icon(
                          user.isGuest
                              ? Icons.person_outline
                              : Icons.verified_user_outlined,
                          size: 16,
                          color: scheme.primary,
                        ),
                        label: Text(
                          user.isGuest ? 'Guest Account' : 'Standard Account',
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      if (user.bio.isNotEmpty) ...[
                        const SizedBox(height: LexivoSpacing.sm),
                        Text(
                          user.bio,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onPrimaryContainer
                                .withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                      const SizedBox(height: LexivoSpacing.md),
                      FilledButton.tonalIcon(
                        onPressed: () => _showEditProfileDialog(context, user),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Profile'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),

                // 2. Personal Details Card
                Text(
                  'PERSONAL INFORMATION',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text('Full name'),
                        subtitle: Text(user.displayName),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(
                          user.isGuest ? 'Not linked (guest session)' : user.email,
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.flag_outlined),
                        title: const Text('Learning focus'),
                        subtitle: Text(
                          user.learningGoal.isNotEmpty
                              ? user.learningGoal
                              : 'Not set',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),

                // 3. Learning Statistics
                Text(
                  'LEARNING STATISTICS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileStatTile(
                        label: 'Words learned',
                        value: '${service.masteredCount}/${service.totalCount}',
                        icon: Icons.school_outlined,
                        color: semantics.success,
                      ),
                    ),
                    const SizedBox(width: LexivoSpacing.sm),
                    Expanded(
                      child: _ProfileStatTile(
                        label: 'Saved words',
                        value: '${service.savedCount}',
                        icon: Icons.bookmark_outline,
                        color: semantics.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileStatTile(
                        label: 'Quizzes done',
                        value: '${service.quizzesCompleted}',
                        icon: Icons.quiz_outlined,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: LexivoSpacing.sm),
                    Expanded(
                      child: _ProfileStatTile(
                        label: 'Accuracy',
                        value: service.quizzesCompleted > 0
                            ? '$accuracyPercent%'
                            : '—',
                        icon: Icons.insights_outlined,
                        color: semantics.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(LexivoSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Daily goal',
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              '${service.reviewedToday}/${service.settings.dailyGoal} reviewed',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: LexivoSpacing.xs),
                        ClipRRect(
                          borderRadius: LexivoRadii.pillAll,
                          child: LinearProgressIndicator(
                            value: service.dailyProgress,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: LexivoSpacing.sm),
                        Text(
                          'Overall mastery: $masteryPercent% · ${service.learningHistory.length} activities logged',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),

                // 4. Account Options
                Text(
                  'ACCOUNT OPTIONS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.insights_outlined),
                        title: const Text('Learning progress'),
                        subtitle: const Text(
                          'Detailed accuracy and category mastery',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LearningProgressScreen(
                              service: service,
                              onOpenPractice: onOpenPractice,
                            ),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.history),
                        title: const Text('Learning history'),
                        subtitle: const Text(
                          'Revisit studied words and completed activities',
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
                        leading: const Icon(Icons.bookmarks_outlined),
                        title: const Text('Saved words'),
                        subtitle: Text('${service.savedCount} bookmarked'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SavedWordsScreen(
                              service: service,
                              onPracticeSaved: onOpenPractice,
                            ),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.explore_outlined),
                        title: const Text('Replay onboarding'),
                        subtitle: const Text('Review Lexivo feature tour'),
                        trailing: const Icon(Icons.chevron_right),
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
                        leading: Icon(Icons.logout, color: scheme.error),
                        title: Text(
                          'Sign out',
                          style: TextStyle(color: scheme.error),
                        ),
                        subtitle: const Text('Switch or exit your account'),
                        onTap: () => _confirmSignOut(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LexivoSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: LexivoSpacing.xs),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.user,
    required this.authService,
  });

  final UserProfile user;
  final AuthService authService;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _goalController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.displayName);
    _goalController = TextEditingController(text: widget.user.learningGoal);
    _bioController = TextEditingController(text: widget.user.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: AuthService.validateDisplayName,
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _goalController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Learning focus',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _bioController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Bio (optional)',
                  hintText: 'A short note about your learning goals',
                  prefixIcon: Icon(Icons.edit_note),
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
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              final result = widget.authService.updateProfile(
                displayName: _nameController.text,
                learningGoal: _goalController.text,
                bio: _bioController.text,
              );
              Navigator.of(context).pop(result);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
