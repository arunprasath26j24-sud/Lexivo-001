import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/lexivo_spacing.dart';
import '../widgets/lexivo_logo.dart';
import 'register_screen.dart';

/// Validated login screen with email, password, show/hide toggle,
/// remember me, forgot password dialog, demo quick-fill, and guest entry.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authService,
    this.onSuccess,
  });

  final AuthService authService;
  final VoidCallback? onSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  late bool _rememberMe;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController =
        TextEditingController(text: widget.authService.lastEmail);
    _rememberMe = widget.authService.rememberMe;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final result = await widget.authService.signIn(
      email: _emailController.text,
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      widget.onSuccess?.call();
    } else {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  void _fillDemoCredentials() {
    setState(() {
      _emailController.text = AuthService.demoEmail;
      _passwordController.text = AuthService.demoPassword;
      _errorMessage = null;
    });
    _formKey.currentState?.validate();
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => RegisterScreen(
          authService: widget.authService,
          onRegistered: () {
            Navigator.of(routeContext).pop();
            widget.onSuccess?.call();
          },
          onBackToLogin: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetController =
        TextEditingController(text: _emailController.text.trim());
    final resetFormKey = GlobalKey<FormState>();

    final submittedEmail = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset password'),
        content: Form(
          key: resetFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter the email linked to your Lexivo account to send reset instructions.',
              ),
              const SizedBox(height: LexivoSpacing.md),
              TextFormField(
                controller: resetController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: AuthService.validateEmail,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (resetFormKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(resetController.text.trim());
              }
            },
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
    resetController.dispose();

    if (submittedEmail != null && mounted) {
      final result = widget.authService.requestPasswordReset(submittedEmail);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? 'Password reset instructions prepared for $submittedEmail.'
                : result.errorMessage ?? 'Unable to process request.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.surface,
                  Color.lerp(scheme.surface, scheme.primaryContainer, 0.28)!,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(LexivoSpacing.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: LexivoLogo(size: 72)),
                      const SizedBox(height: LexivoSpacing.md),
                      Text(
                        'Welcome back',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: LexivoSpacing.xxs),
                      Text(
                        'Sign in to continue building your Lexivo vocabulary.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.xl),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(LexivoSpacing.lg),
                          child: AutofillGroup(
                            child: Form(
                              key: _formKey,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_errorMessage != null) ...[
                                    Container(
                                      padding: const EdgeInsets.all(
                                        LexivoSpacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.errorContainer,
                                        borderRadius: LexivoRadii.mdAll,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            size: 20,
                                            color: scheme.onErrorContainer,
                                          ),
                                          const SizedBox(
                                            width: LexivoSpacing.xs,
                                          ),
                                          Expanded(
                                            child: Text(
                                              _errorMessage!,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: scheme.onErrorContainer,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: LexivoSpacing.md),
                                  ],
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      hintText: 'you@example.com',
                                      prefixIcon: Icon(Icons.email_outlined),
                                    ),
                                    validator: AuthService.validateEmail,
                                    onFieldSubmitted: (_) =>
                                        _passwordFocus.requestFocus(),
                                  ),
                                  const SizedBox(height: LexivoSpacing.md),
                                  TextFormField(
                                    controller: _passwordController,
                                    focusNode: _passwordFocus,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      hintText: 'Enter your password',
                                      prefixIcon:
                                          const Icon(Icons.lock_outline),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                    validator: AuthService.validatePassword,
                                    onFieldSubmitted: (_) => _submit(),
                                  ),
                                  const SizedBox(height: LexivoSpacing.xs),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Checkbox(
                                            value: _rememberMe,
                                            visualDensity:
                                                VisualDensity.compact,
                                            onChanged: (value) {
                                              final next = value ?? false;
                                              setState(
                                                () => _rememberMe = next,
                                              );
                                              widget.authService
                                                  .setRememberMe(next);
                                            },
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              final next = !_rememberMe;
                                              setState(
                                                () => _rememberMe = next,
                                              );
                                              widget.authService
                                                  .setRememberMe(next);
                                            },
                                            child: Text(
                                              'Remember me',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                      TextButton(
                                        onPressed: _showForgotPasswordDialog,
                                        child: const Text('Forgot password?'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: LexivoSpacing.sm),
                                  FilledButton(
                                    onPressed: _isSubmitting ? null : _submit,
                                    child: _isSubmitting
                                        ? SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: scheme.onPrimary,
                                            ),
                                          )
                                        : const Text('Sign In'),
                                  ),
                                  const SizedBox(height: LexivoSpacing.sm),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      widget.authService.continueAsGuest();
                                      widget.onSuccess?.call();
                                    },
                                    icon: const Icon(Icons.person_outline),
                                    label: const Text('Continue as Guest'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.md),
                      Card(
                        color: scheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: LexivoSpacing.md,
                            vertical: LexivoSpacing.sm,
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: LexivoSpacing.xs,
                            runSpacing: LexivoSpacing.xxs,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Demo credentials',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  Text(
                                    '${AuthService.demoEmail} · ${AuthService.demoPassword}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              TextButton.icon(
                                onPressed: _fillDemoCredentials,
                                icon: const Icon(Icons.auto_fix_high, size: 16),
                                label: const Text('Fill demo'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'New to Lexivo?',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: _openRegister,
                            child: const Text('Create account'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
