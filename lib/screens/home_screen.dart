import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yks_quiz/constants/subjects.dart';
import 'package:yks_quiz/constants/strings.dart';
import 'package:yks_quiz/models/models.dart';
import 'package:yks_quiz/providers/providers.dart';
import 'package:yks_quiz/screens/quiz_screen.dart';
import 'package:yks_quiz/screens/flashcard_screen.dart';
import 'package:yks_quiz/screens/progress_screen.dart';
import 'package:yks_quiz/widgets/subject_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remaining = ref.watch(remainingQuestionsProvider);
    final isPremium = ref.watch(premiumProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          // İlerleme butonu
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: AppStrings.progress,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProgressScreen(),
              ),
            ),
          ),
          // Premium butonu
          if (!isPremium)
            TextButton.icon(
              onPressed: () => _showPremiumDialog(context, ref),
              icon: const Icon(Icons.star, size: 18),
              label: const Text('Premium'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Günlük limit bilgisi
          if (!isPremium)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${AppStrings.remaining}: $remaining / $dailyFreeLimit',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Ders listesi
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              itemCount: allSubjects.length,
              itemBuilder: (context, index) {
                final subject = allSubjects[index];
                return SubjectCard(
                  subject: subject,
                  onTap: () => _showModeDialog(context, ref, subject),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Quiz / Flashcard mod seçimi
  void _showModeDialog(
    BuildContext context,
    WidgetRef ref,
    Subject subject,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subject.name,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ModeButton(
                    icon: Icons.quiz,
                    label: AppStrings.quiz,
                    color: Colors.blue,
                    onTap: () {
                      Navigator.pop(context);
                      ref.read(selectedSubjectProvider.notifier).state =
                          subject;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(subject: subject),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ModeButton(
                    icon: Icons.style,
                    label: AppStrings.flashcards,
                    color: Colors.orange,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              FlashcardScreen(subject: subject),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showPremiumDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.star, color: Colors.amber),
            SizedBox(width: 8),
            Text('Premium'),
          ],
        ),
        content: const Text(
          'Premium ile sınırsız soru çöz, reklamsız çalış!\n\n'
          '(Bu demo versiyonunda satın alma simüle edilmektedir.)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(premiumProvider.notifier).setPremium(true);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Premium aktif edildi!'),
                ),
              );
            },
            child: const Text('Aktifleştir'),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ModeButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Icon(icon, size: 36, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
