import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Private mental-math stats kept only on this phone.
///
/// The streak counts completed rounds with at least 7 correct answers out of
/// 10. There is no account, server or public leaderboard.
class MathStatsStore {
  MathStatsStore(this._prefs);

  static const String storageKey = 'mental_math_stats_v1';
  static const int streakTarget = 7;

  final SharedPreferences _prefs;
  int _bestScore = 0;
  int _streak = 0;
  int _bestStreak = 0;

  int get bestScore => _bestScore;
  int get streak => _streak;
  int get bestStreak => _bestStreak;

  void load() {
    final String? raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return;
    }
    try {
      final Map<String, dynamic> json =
          jsonDecode(raw) as Map<String, dynamic>;
      _bestScore = (json['bestScore'] as num?)?.toInt() ?? 0;
      _streak = (json['streak'] as num?)?.toInt() ?? 0;
      _bestStreak = (json['bestStreak'] as num?)?.toInt() ?? 0;
    } catch (_) {
      // Unreadable stats: start clean instead of crashing.
      _bestScore = 0;
      _streak = 0;
      _bestStreak = 0;
    }
  }

  /// Records a finished round and saves the updated stats on this phone.
  Future<void> recordRound(int score) async {
    if (score > _bestScore) {
      _bestScore = score;
    }
    if (score >= streakTarget) {
      _streak++;
      if (_streak > _bestStreak) {
        _bestStreak = _streak;
      }
    } else {
      _streak = 0;
    }
    await _save();
  }

  Future<void> _save() async {
    await _prefs.setString(
      storageKey,
      jsonEncode(<String, int>{
        'bestScore': _bestScore,
        'streak': _streak,
        'bestStreak': _bestStreak,
      }),
    );
  }
}
