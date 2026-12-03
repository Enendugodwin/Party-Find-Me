import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_settings.dart';
import '../models/group.dart';

/// What survives a page reload.
class SavedSession {
  const SavedSession({
    this.userName,
    this.group,
    this.pausedUntil,
    this.pausedIndefinitely = false,
    this.alerts = const AlertSettings(),
  });

  final String? userName;
  final Group? group;
  final DateTime? pausedUntil;
  final bool pausedIndefinitely;
  final AlertSettings alerts;

  Map<String, Object?> toJson() => {
        'userName': userName,
        'group': group?.toJson(),
        'pausedUntil': pausedUntil?.toUtc().toIso8601String(),
        'pausedIndefinitely': pausedIndefinitely,
        'alerts': alerts.toJson(),
      };

  /// Returns null for anything unreadable, so a bad entry never blocks start-up.
  static SavedSession? fromJson(Object? json) {
    if (json is! Map) return null;
    final name = json['userName'];
    final until = json['pausedUntil'];
    final alerts = json['alerts'];
    return SavedSession(
      userName: name is String ? name : null,
      group: Group.fromJson(json['group']),
      pausedUntil: until is String ? DateTime.tryParse(until)?.toLocal() : null,
      pausedIndefinitely: json['pausedIndefinitely'] == true,
      alerts: alerts is Map
          ? AlertSettings.fromJson(Map<String, Object?>.from(alerts))
          : const AlertSettings(),
    );
  }
}

abstract class SessionStore {
  Future<SavedSession?> load();
  Future<void> save(SavedSession session);
  Future<void> clear();
}

/// Keeps the session in memory only. Used by tests.
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.saved]);

  SavedSession? saved;

  @override
  Future<SavedSession?> load() async => saved;

  @override
  Future<void> save(SavedSession session) async => saved = session;

  @override
  Future<void> clear() async => saved = null;
}

/// Stores the session on the device (localStorage on web).
class PrefsSessionStore implements SessionStore {
  PrefsSessionStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const key = 'party_find_me.session.v1';
  final SharedPreferencesAsync _prefs;

  @override
  Future<SavedSession?> load() async {
    try {
      final raw = await _prefs.getString(key);
      if (raw == null) return null;
      return SavedSession.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(SavedSession session) =>
      _prefs.setString(key, jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _prefs.remove(key);
}
