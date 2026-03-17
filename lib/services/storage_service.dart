import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yks_quiz/models/models.dart';

class StorageService {
  static const _progressPrefix = 'progress_';
  static const _premiumKey = 'is_premium';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- İlerleme ---

  UserProgress getProgress(String subjectId) {
    final key = '$_progressPrefix$subjectId';
    final jsonStr = _prefs.getString(key);

    if (jsonStr == null) {
      return UserProgress(
        subjectId: subjectId,
        totalAnswered: 0,
        totalCorrect: 0,
        answeredQuestionIds: [],
        dailyQuestionsUsed: 0,
        lastActiveDate: _today(),
      );
    }

    return UserProgress.fromJson(
      json.decode(jsonStr) as Map<String, dynamic>,
    );
  }

  Future<void> saveProgress(UserProgress progress) async {
    final key = '$_progressPrefix${progress.subjectId}';
    await _prefs.setString(key, json.encode(progress.toJson()));
  }

  // Tüm derslerin ilerlemesini getir
  Map<String, UserProgress> getAllProgress(List<String> subjectIds) {
    return {
      for (final id in subjectIds) id: getProgress(id),
    };
  }

  // --- Günlük Soru Limiti ---

  int getDailyUsed(String subjectId) {
    final progress = getProgress(subjectId);

    // Yeni gün başladıysa sıfırla
    if (progress.lastActiveDate != _today()) {
      return 0;
    }
    return progress.dailyQuestionsUsed;
  }

  int getTotalDailyUsed(List<String> subjectIds) {
    return subjectIds.fold(0, (sum, id) => sum + getDailyUsed(id));
  }

  // --- Premium ---

  bool get isPremium => _prefs.getBool(_premiumKey) ?? false;

  Future<void> setPremium(bool value) async {
    await _prefs.setBool(_premiumKey, value);
  }

  // --- Yardımcı ---

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> resetAllProgress() async {
    final keys =
        _prefs.getKeys().where((k) => k.startsWith(_progressPrefix));
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}