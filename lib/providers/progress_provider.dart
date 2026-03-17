import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yks_quiz/models/models.dart';
import 'package:yks_quiz/services/services.dart';
import 'package:yks_quiz/constants/subjects.dart';

// Storage servis provider
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider henüz override edilmedi');
});

// Tek bir dersin ilerlemesi
final progressProvider =
    StateNotifierProvider.family<ProgressNotifier, UserProgress, String>(
  (ref, subjectId) {
    final storage = ref.read(storageServiceProvider);
    final initial = storage.getProgress(subjectId);
    return ProgressNotifier(initial, storage);
  },
);

class ProgressNotifier extends StateNotifier<UserProgress> {
  final StorageService _storage;

  ProgressNotifier(super.state, this._storage);

  // Quiz bittiğinde çağrılır
  Future<void> recordQuizResult({
    required int answered,
    required int correct,
    required List<String> questionIds,
  }) async {
    final today = _today();
    final resetDaily = state.lastActiveDate != today;

    state = state.copyWith(
      totalAnswered: state.totalAnswered + answered,
      totalCorrect: state.totalCorrect + correct,
      answeredQuestionIds: [
        ...state.answeredQuestionIds,
        ...questionIds,
      ],
      dailyQuestionsUsed:
          (resetDaily ? 0 : state.dailyQuestionsUsed) + answered,
      lastActiveDate: today,
    );

    await _storage.saveProgress(state);
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

// Günlük toplam kullanım
final dailyUsageProvider = Provider<int>((ref) {
  final subjectIds = allSubjects.map((s) => s.id).toList();
  int total = 0;
  for (final id in subjectIds) {
    final progress = ref.watch(progressProvider(id));
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    if (progress.lastActiveDate == todayStr) {
      total += progress.dailyQuestionsUsed;
    }
  }
  return total;
});