import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:yks_quiz/constants/subjects.dart';
import 'package:yks_quiz/constants/strings.dart';
import 'package:yks_quiz/providers/providers.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Tüm derslerin toplam istatistikleri
    int totalAnswered = 0;
    int totalCorrect = 0;

    for (final subject in allSubjects) {
      final p = ref.watch(progressProvider(subject.id));
      totalAnswered += p.totalAnswered;
      totalCorrect += p.totalCorrect;
    }

    final overallRate =
        totalAnswered == 0 ? 0.0 : totalCorrect / totalAnswered;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.progress)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Genel istatistik kartı
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Genel Durum',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _OverallStat(
                        label: AppStrings.questionsAnswered,
                        value: '$totalAnswered',
                        icon: Icons.quiz,
                        color: Colors.blue,
                      ),
                      _OverallStat(
                        label: AppStrings.successRate,
                        value: '${(overallRate * 100).toInt()}%',
                        icon: Icons.trending_up,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Ders bazlı ilerleme
          Text(
            'Ders Bazlı İlerleme',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          ...allSubjects.map((subject) {
            final progress = ref.watch(progressProvider(subject.id));
            final rate = progress.successRate;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(subject.icon, color: subject.color, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          subject.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${progress.totalCorrect}/${progress.totalAnswered}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearPercentIndicator(
                      padding: EdgeInsets.zero,
                      lineHeight: 8,
                      percent: rate.clamp(0.0, 1.0),
                      backgroundColor:
                          subject.color.withValues(alpha: 0.15),
                      progressColor: subject.color,
                      barRadius: const Radius.circular(4),
                      animation: true,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      progress.totalAnswered == 0
                          ? 'Henüz soru çözülmedi'
                          : '${(rate * 100).toInt()}% başarı',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _OverallStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _OverallStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
    );
  }
}
