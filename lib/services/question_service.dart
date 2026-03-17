import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:yks_quiz/models/models.dart';

class QuestionService {
  final Map<String, List<Question>> _cache = {};

  Future<List<Question>> loadQuestions(String jsonFile) async {
    // Önbellekte varsa tekrar yükleme
    if (_cache.containsKey(jsonFile)) {
      return _cache[jsonFile]!;
    }

    // assets/data/ klasöründen JSON oku
    final jsonString =
        await rootBundle.loadString('assets/data/$jsonFile');
    final List<dynamic> jsonList = json.decode(jsonString) as List;

    final questions =
        jsonList.map((q) => Question.fromJson(q as Map<String, dynamic>)).toList();

    _cache[jsonFile] = questions;
    return questions;
  }

  // Quiz modu için soruları karıştırıp döndür
  List<Question> getShuffledQuestions(
    List<Question> questions, {
    List<String> excludeIds = const [],
    int? limit,
  }) {
    final filtered =
        questions.where((q) => !excludeIds.contains(q.id)).toList()..shuffle();

    if (limit != null && filtered.length > limit) {
      return filtered.sublist(0, limit);
    }
    return filtered;
  }

  // Konuya göre filtrele
  List<Question> getByTopic(List<Question> questions, String topic) {
    return questions.where((q) => q.topic == topic).toList();
  }

  // Bir dersteki tüm konu başlıklarını getir
  List<String> getTopics(List<Question> questions) {
    return questions.map((q) => q.topic).toSet().toList();
  }
}