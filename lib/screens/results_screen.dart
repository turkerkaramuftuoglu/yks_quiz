import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:yks_quiz/models/models.dart';
import 'package:yks_quiz/constants/strings.dart';

class ResultsScreen extends StatelessWidget {
  final Subject subject;
  final int totalQuestions;
  final int correctAnswers;

  const ResultsScreen({
    super.key,
    required this.subject,
    required this.totalQuestions,
    required this.correctAnswers,
  });

  @override
  Widget build(BuildContext context) {
    final percent =
        totalQuestions == 0 ? 0.0 : correctAnswers / totalQuestions;
    final wrongAnswers = totalQuestions - correctAnswers;

    Color resultColor;
    String resultEmoji;
    String resultText;

    if (percent >= 0.8) {
      resultColor = Colors.green;
      resultEmoji = '🎉';
      resultText = 'Harika!';
    } else if (percent >= 0.6) {
      resultColor = Colors.orange;
      resultEmoji = '👍';
      resultText = 'İyi gidiyorsun!';
    } else {
      resultColor = Colors.red;
      resultEmoji = '💪';
      resultText = 'Tekrar dene!';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sonuçlar'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Emoji + mesaj
              Text(
                resultEmoji,
                style: const TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 8),
              Text(
                resultText,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: resultColor,
                    ),
              ),
              const SizedBox(height: 32),

              // Büyük skor göstergesi
              CircularPercentIndicator(
                radius: 80,
                lineWidth: 10,
                percent: percent.clamp(0.0, 1.0),
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(percent * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: resultColor,
                      ),
                    ),
                    Text(
                      '$correctAnswers/$totalQuestions',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                progressColor: resultColor,
                backgroundColor: resultColor.withValues(alpha: 0.15),
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 800,
              ),
              const SizedBox(height: 32),

              // Doğru / Yanlış detay
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StatBox(
                    label: AppStrings.correct,
                    value: '$correctAnswers',
                    color: Colors.green,
                    icon: Icons.check_circle,
                  ),
                  const SizedBox(width: 24),
                  _StatBox(
                    label: AppStrings.wrong,
                    value: '$wrongAnswers',
                    color: Colors.red,
                    icon: Icons.cancel,
                  ),
                ],
              ),

              const Spacer(),

              // Butonlar
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    // Quize geri dön (yeni sorularla)
                    Navigator.pop(context);
                  },
                  child: const Text(AppStrings.tryAgain),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    // Ana sayfaya dön
                    Navigator.popUntil(
                      context,
                      (route) => route.isFirst,
                    );
                  },
                  child: const Text(AppStrings.backToHome),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
