import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import 'package:yks_quiz/models/models.dart';

class FlashcardWidget extends StatelessWidget {
  final Question question;
  final GlobalKey<FlipCardState>? flipKey;

  const FlashcardWidget({
    super.key,
    required this.question,
    this.flipKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FlipCard(
      key: flipKey,
      direction: FlipDirection.HORIZONTAL,
      front: _buildSide(
        context,
        color: theme.colorScheme.primaryContainer,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Konu etiketi
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                question.topic,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Soru metni
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                question.questionText,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // İpucu
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.touch_app,
                  size: 16,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
                const SizedBox(width: 4),
                Text(
                  'Cevabı görmek için dokun',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      back: _buildSide(
        context,
        color: theme.colorScheme.tertiaryContainer,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lightbulb, size: 32, color: Colors.amber),
            const SizedBox(height: 16),

            // Doğru cevap
            Text(
              'Doğru Cevap:',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                question.options[question.correctIndex],
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.green.shade700,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Açıklama
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                question.explanation,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSide(
    BuildContext context, {
    required Color color,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }
}
