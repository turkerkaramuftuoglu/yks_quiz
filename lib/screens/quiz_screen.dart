import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yks_quiz/models/models.dart';
import 'package:yks_quiz/providers/providers.dart';
import 'package:yks_quiz/constants/strings.dart';
import 'package:yks_quiz/widgets/quiz_option.dart';
import 'package:yks_quiz/widgets/timer_widget.dart';
import 'package:yks_quiz/screens/results_screen.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final Subject subject;

  const QuizScreen({super.key, required this.subject});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final _timerKey = GlobalKey<TimerWidgetState>();
  bool _answered = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final service = ref.read(questionServiceProvider);
    final allQuestions =
        await service.loadQuestions(widget.subject.jsonFile);
    final progress =
        ref.read(progressProvider(widget.subject.id));

    // Freemium kontrolü
    final canAnswer = ref.read(canAnswerProvider);
    if (!canAnswer) {
      if (mounted) {
        _showLimitDialog();
        return;
      }
    }

    // Cevaplanmış soruları çıkar, karıştır
    final questions = service.getShuffledQuestions(
      allQuestions,
      excludeIds: progress.answeredQuestionIds,
      limit: 5, // quiz başına 5 soru
    );

    if (questions.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.noQuestions)),
        );
        Navigator.pop(context);
      }
      return;
    }

    ref.read(quizProvider.notifier).reset(questions);
    setState(() => _loading = false);
  }

  void _showLimitDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text(AppStrings.dailyLimit),
        content: const Text(AppStrings.dailyLimitDesc),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(AppStrings.backToHome),
          ),
          FilledButton(
            onPressed: () {
              ref.read(premiumProvider.notifier).setPremium(true);
              Navigator.pop(context);
              _loadQuiz();
            },
            child: const Text(AppStrings.goPremium),
          ),
        ],
      ),
    );
  }

  void _onAnswer(int index) {
    if (_answered) return;
    setState(() => _answered = true);
    _timerKey.currentState?.stop();
    ref.read(quizProvider.notifier).selectAnswer(index);
  }

  void _onTimeUp() {
    if (_answered) return;
    setState(() => _answered = true);
    ref.read(quizProvider.notifier).timeUp();
  }

  void _onNext() {
    final quiz = ref.read(quizProvider);

    if (quiz.isLastQuestion) {
      // Quiz bitti → sonuçları kaydet
      _saveAndNavigate(quiz);
    } else {
      ref.read(quizProvider.notifier).nextQuestion();
      setState(() => _answered = false);
      _timerKey.currentState?.reset();
    }
  }

  Future<void> _saveAndNavigate(QuizState quiz) async {
    // İlerlemeyi kaydet
    final questionIds =
        quiz.questions.map((q) => q.id).toList();
    await ref
        .read(progressProvider(widget.subject.id).notifier)
        .recordQuizResult(
          answered: quiz.totalQuestions,
          correct: quiz.correctCount,
          questionIds: questionIds,
        );

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultsScreen(
            subject: widget.subject,
            totalQuestions: quiz.totalQuestions,
            correctAnswers: quiz.correctCount,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.subject.name)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final quiz = ref.watch(quizProvider);
    final question = quiz.currentQuestion;
    final selectedIndex = quiz.selectedAnswers[quiz.currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Text(
                '${quiz.currentIndex + 1}/${quiz.totalQuestions}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timer + konu
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: widget.subject.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    question.topic,
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.subject.color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                TimerWidget(
                  key: _timerKey,
                  seconds: 60,
                  onTimeUp: _onTimeUp,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Soru metni
            Text(
              question.questionText,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 24),

            // Şıklar
            ...List.generate(question.options.length, (i) {
              return QuizOption(
                text: question.options[i],
                index: i,
                selectedIndex: selectedIndex,
                correctIndex: question.correctIndex,
                showResult: _answered,
                onTap: () => _onAnswer(i),
              );
            }),

            // Açıklama (cevaptan sonra)
            if (_answered) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          selectedIndex == question.correctIndex
                              ? Icons.check_circle
                              : Icons.info,
                          size: 18,
                          color: selectedIndex == question.correctIndex
                              ? Colors.green
                              : Colors.orange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          selectedIndex == question.correctIndex
                              ? AppStrings.correct
                              : selectedIndex == null
                                  ? AppStrings.timeUp
                                  : AppStrings.wrong,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: selectedIndex ==
                                    question.correctIndex
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      question.explanation,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],

            const Spacer(),

            // Sonraki / Bitir butonu
            if (_answered)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _onNext,
                  child: Text(
                    quiz.isLastQuestion
                        ? AppStrings.finish
                        : AppStrings.next,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
