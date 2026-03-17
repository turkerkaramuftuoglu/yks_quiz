import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:yks_quiz/models/models.dart';
import 'package:yks_quiz/providers/providers.dart';

class SubjectCard extends ConsumerWidget {
  final Subject subject;
  final VoidCallback onTap;

  const SubjectCard({
    super.key,
    required this.subject,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider(subject.id));
    final percent = progress.successRate;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Ders ikonu
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: subject.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  subject.icon,
                  color: subject.color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),

              // Ders adı + istatistik
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${progress.totalAnswered} soru çözüldü',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              // Başarı yüzdesi
              if (progress.totalAnswered > 0)
                CircularPercentIndicator(
                  radius: 24,
                  lineWidth: 4,
                  percent: percent.clamp(0.0, 1.0),
                  center: Text(
                    '${(percent * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  progressColor: subject.color,
                  backgroundColor: subject.color.withValues(alpha: 0.15),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
