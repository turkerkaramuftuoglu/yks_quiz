import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yks_quiz/services/services.dart';
import 'package:yks_quiz/providers/progress_provider.dart';

const dailyFreeLimit = 20;

final premiumProvider =
    StateNotifierProvider<PremiumNotifier, bool>((ref) {
  final storage = ref.read(storageServiceProvider);
  return PremiumNotifier(storage);
});

class PremiumNotifier extends StateNotifier<bool> {
  final StorageService _storage;

  PremiumNotifier(this._storage) : super(_storage.isPremium);

  Future<void> setPremium(bool value) async {
    await _storage.setPremium(value);
    state = value;
  }
}

// Bugün soru çözebilir mi?
final canAnswerProvider = Provider<bool>((ref) {
  final isPremium = ref.watch(premiumProvider);
  if (isPremium) return true;

  final dailyUsed = ref.watch(dailyUsageProvider);
  return dailyUsed < dailyFreeLimit;
});

// Kalan hak
final remainingQuestionsProvider = Provider<int>((ref) {
  final isPremium = ref.watch(premiumProvider);
  if (isPremium) return -1; // sınırsız

  final dailyUsed = ref.watch(dailyUsageProvider);
  final remaining = dailyFreeLimit - dailyUsed;
  return remaining < 0 ? 0 : remaining;
});