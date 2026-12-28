import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

class AuthResult {
  const AuthResult._({
    required this.success,
    this.errorMessage,
  });

  const AuthResult.success() : this._(success: true);

  const AuthResult.failure(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
}

class _StoredAccount {
  _StoredAccount({
    required this.email,
    required this.password,
    required this.displayName,
  });

  final String email;
  String password;
  String displayName;
  String learningGoal = 'Daily communication & fluency';
  String bio = '';
}

/// Manages local authentication state for Lexivo.
class AuthService extends ChangeNotifier {
  static const String demoEmail = 'demo@lexivo.app';
  static const String demoPassword = 'Lexivo123';

  static final RegExp emailPattern =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  final Map<String, _StoredAccount> _accounts = {
    demoEmail: _StoredAccount(
      email: demoEmail,
      password: demoPassword,
      displayName: 'Alex Rivera',
    ),
  };

  UserProfile? _currentUser;
  bool _rememberMe = true;
  String _lastEmail = '';

  UserProfile? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  bool get rememberMe => _rememberMe;
  String get lastEmail => _lastEmail;

  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your full name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email address.';
    if (!emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address (e.g. name@example.com).';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter your password.';
    if (text.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please confirm your password.';
    if (text != password) return 'Passwords do not match.';
    return null;
  }

  /// Returns a password strength score from 0 (empty) to 4 (strong).
  static int passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 6) score += 1;
    if (password.length >= 10) score += 1;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score += 1;
    }
    if (RegExp(r'[0-9]').hasMatch(password) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      score += 1;
    }
    return score.clamp(1, 4);
  }

  void setRememberMe(bool value) {
    if (_rememberMe == value) return;
    _rememberMe = value;
    notifyListeners();
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);

    final passwordError = validatePassword(password);
    if (passwordError != null) return AuthResult.failure(passwordError);

    final account = _accounts[normalizedEmail];
    if (account == null || account.password != password) {
      return const AuthResult.failure(
        'Incorrect email or password. Try the demo account below.',
      );
    }

    _rememberMe = rememberMe;
    _lastEmail = rememberMe ? account.email : '';
    _currentUser = UserProfile(
      email: account.email,
      displayName: account.displayName,
      learningGoal: account.learningGoal,
      bio: account.bio,
    );
    notifyListeners();
    return const AuthResult.success();
  }

  AuthResult registerAccount({
    required String displayName,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = displayName.trim();
    if (trimmedName.isEmpty) {
      return const AuthResult.failure('Please enter your name.');
    }
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);

    final passwordError = validatePassword(password);
    if (passwordError != null) return AuthResult.failure(passwordError);

    if (_accounts.containsKey(normalizedEmail)) {
      return const AuthResult.failure(
        'An account with this email already exists.',
      );
    }

    _accounts[normalizedEmail] = _StoredAccount(
      email: normalizedEmail,
      password: password,
      displayName: trimmedName,
    );
    _lastEmail = normalizedEmail;
    _currentUser = UserProfile(
      email: normalizedEmail,
      displayName: trimmedName,
    );
    notifyListeners();
    return const AuthResult.success();
  }

  AuthResult requestPasswordReset(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);
    return const AuthResult.success();
  }

  void continueAsGuest() {
    _currentUser = const UserProfile(
      email: 'guest@local',
      displayName: 'Guest Learner',
      learningGoal: 'Explore Lexivo vocabulary',
      isGuest: true,
    );
    notifyListeners();
  }

  AuthResult updateProfile({
    required String displayName,
    String? learningGoal,
    String? bio,
  }) {
    final user = _currentUser;
    if (user == null) {
      return const AuthResult.failure('No active user session.');
    }
    final nameError = validateDisplayName(displayName);
    if (nameError != null) return AuthResult.failure(nameError);

    final trimmedName = displayName.trim();
    final trimmedGoal = (learningGoal ?? user.learningGoal).trim();
    final trimmedBio = (bio ?? user.bio).trim();

    _currentUser = user.copyWith(
      displayName: trimmedName,
      learningGoal: trimmedGoal,
      bio: trimmedBio,
    );

    if (!user.isGuest) {
      final account = _accounts[user.email];
      if (account != null) {
        account.displayName = trimmedName;
        account.learningGoal = trimmedGoal;
        account.bio = trimmedBio;
      }
    }

    notifyListeners();
    return const AuthResult.success();
  }

  AuthResult changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    final user = _currentUser;
    if (user == null || user.isGuest) {
      return const AuthResult.failure(
        'Password changes are only available for registered accounts.',
      );
    }
    final account = _accounts[user.email];
    if (account == null || account.password != currentPassword) {
      return const AuthResult.failure('Current password is incorrect.');
    }
    final newError = validatePassword(newPassword);
    if (newError != null) return AuthResult.failure(newError);

    account.password = newPassword;
    notifyListeners();
    return const AuthResult.success();
  }

  void signOut() {
    if (_currentUser == null) return;
    _currentUser = null;
    notifyListeners();
  }
}
