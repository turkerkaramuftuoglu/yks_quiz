import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yks_quiz/models/models.dart';
import 'package:yks_quiz/services/services.dart';

// Servis provider'ları
final questionServiceProvider = Provider((ref) => QuestionService());

// Seçili ders
final selectedSubjectProvider = StateProvider<Subject?>((ref) => null);

// Soruları yükle
final questionsProvider =
    FutureProvider.family<List<Question>, String>((ref, jsonFile) async {
  final service = ref.read(questionServiceProvider);
  return service.loadQuestions(jsonFile);
});

// Quiz state
class QuizState {
  final List<Question> questions;
  final int currentIndex;
  final Map<int, int?> selectedAnswers; // index -> seçilen şık
  final bool isFinished;
  final int timePerQuestion; // saniye

  const QuizState({
    required this.questions,
    this.currentIndex = 0,
    this.selectedAnswers = const {},
    this.isFinished = false,
    this.timePerQuestion = 60,
  });

  Question get currentQuestion => questions[currentIndex];
  int get totalQuestions => questions.length;
  bool get isLastQuestion => currentIndex == questions.length - 1;

  int get correctCount => selectedAnswers.entries
      .where((e) =>
          e.value != null &&
          e.value == questions[e.key].correctIndex)
      .length;

  int get answeredCount =>
      selectedAnswers.values.where((v) => v != null).length;

  double get score =>
      totalQuestions == 0 ? 0 : correctCount / totalQuestions;

  QuizState copyWith({
    List<Question>? questions,
    int? currentIndex,
    Map<int, int?>? selectedAnswers,
    bool? isFinished,
    int? timePerQuestion,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      isFinished: isFinished ?? this.isFinished,
      timePerQuestion: timePerQuestion ?? this.timePerQuestion,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier(List<Question> questions)
      : super(QuizState(questions: questions));

  // Şık seç
  void selectAnswer(int optionIndex) {
    if (state.selectedAnswers.containsKey(state.currentIndex)) return;

    final updated = Map<int, int?>.from(state.selectedAnswers);
    updated[state.currentIndex] = optionIndex;
    state = state.copyWith(selectedAnswers: updated);
  }

  // Süre doldu — null cevap kaydet
  void timeUp() {
    if (state.selectedAnswers.containsKey(state.currentIndex)) return;

    final updated = Map<int, int?>.from(state.selectedAnswers);
    updated[state.currentIndex] = null;
    state = state.copyWith(selectedAnswers: updated);
  }

  // Sonraki soru
  void nextQuestion() {
    if (state.isLastQuestion) {
      state = state.copyWith(isFinished: true);
    } else {
      state = state.copyWith(currentIndex: state.currentIndex + 1);
    }
  }

  // Quizi sıfırla
  void reset(List<Question> newQuestions) {
    state = QuizState(questions: newQuestions);
  }
}

final quizProvider =
    StateNotifierProvider<QuizNotifier, QuizState>((ref) {
  return QuizNotifier([]);
});