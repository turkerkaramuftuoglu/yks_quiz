import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yks_quiz/models/models.dart';
import 'package:yks_quiz/providers/providers.dart';
import 'package:yks_quiz/widgets/flashcard_widget.dart';

class FlashcardScreen extends ConsumerStatefulWidget {
  final Subject subject;

  const FlashcardScreen({super.key, required this.subject});

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  List<Question> _questions = [];
  int _currentIndex = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final service = ref.read(questionServiceProvider);
    final questions =
        await service.loadQuestions(widget.subject.jsonFile);
    setState(() {
      _questions = List.from(questions)..shuffle();
      _loading = false;
    });
  }

  void _next() {
    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
    }
  }

  void _previous() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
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

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.subject.name)),
        body: const Center(child: Text('Bu derste henüz soru yok.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.subject.name} - Flashcard'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1}/${_questions.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // İlerleme çubuğu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _questions.length,
                backgroundColor:
                    widget.subject.color.withValues(alpha: 0.15),
                valueColor:
                    AlwaysStoppedAnimation(widget.subject.color),
                minHeight: 4,
              ),
            ),
          ),

          // Flashcard
          Expanded(
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.primaryVelocity != null) {
                  if (details.primaryVelocity! < -100) _next();
                  if (details.primaryVelocity! > 100) _previous();
                }
              },
              child: Center(
                child: FlashcardWidget(
                  key: ValueKey(_currentIndex),
                  question: _questions[_currentIndex],
                ),
              ),
            ),
          ),

          // Navigasyon butonları
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Önceki
                FilledButton.tonal(
                  onPressed: _currentIndex > 0 ? _previous : null,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left, size: 20),
                      SizedBox(width: 4),
                      Text('Önceki'),
                    ],
                  ),
                ),

                // Karıştır
                IconButton(
                  onPressed: () {
                    setState(() {
                      _questions.shuffle();
                      _currentIndex = 0;
                    });
                  },
                  icon: const Icon(Icons.shuffle),
                  tooltip: 'Karıştır',
                ),

                // Sonraki
                FilledButton.tonal(
                  onPressed: _currentIndex < _questions.length - 1
                      ? _next
                      : null,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Sonraki'),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
