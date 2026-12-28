import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first local persistence wrapper backed by [SharedPreferences].
class LocalStorageService {
  static const String stateKey = 'lexivo_state_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences?> _ensurePrefs() async {
    if (_prefs != null) return _prefs;
    try {
      _prefs = await SharedPreferences.getInstance();
      return _prefs;
    } catch (_) {
      return null;
    }
  }

  /// Loads the persisted Lexivo state map, or null if nothing is saved yet.
  Future<Map<String, dynamic>?> loadState() async {
    final prefs = await _ensurePrefs();
    if (prefs == null) return null;
    final raw = prefs.getString(stateKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Saves the complete Lexivo state snapshot as JSON.
  Future<bool> saveState(Map<String, dynamic> state) async {
    final prefs = await _ensurePrefs();
    if (prefs == null) return false;
    try {
      return await prefs.setString(stateKey, jsonEncode(state));
    } catch (_) {
      return false;
    }
  }

  /// Removes the persisted Lexivo state snapshot.
  Future<bool> clearState() async {
    final prefs = await _ensurePrefs();
    if (prefs == null) return false;
    try {
      return await prefs.remove(stateKey);
    } catch (_) {
      return false;
    }
  }
}
