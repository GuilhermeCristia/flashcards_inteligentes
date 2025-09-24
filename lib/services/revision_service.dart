import 'dart:math';
import '../models/flashcard.dart';

class RevisionService {
  // Retorna uma lista de flashcards priorizada para estudo
  static List<Flashcard> getStudyQueue(List<Flashcard> allFlashcards) {
    if (allFlashcards.isEmpty) {
      return [];
    }

    // Cria uma cópia para não modificar a lista original
    final queue = List<Flashcard>.from(allFlashcards);

    // Ordena a lista com base em um "peso"
    // Flashcards com maior dificuldade e revisados há mais tempo aparecem primeiro
    queue.sort((a, b) {
      final weightA = _calculateWeight(a);
      final weightB = _calculateWeight(b);
      return weightB.compareTo(weightA); // Ordem decrescente de peso
    });

    return queue;
  }

  static double _calculateWeight(Flashcard flashcard) {
    // Fator 1: Dificuldade (quanto maior, mais peso)
    final difficultyWeight = pow(flashcard.difficultyLevel, 2);

    // Fator 2: Tempo desde a última revisão (quanto mais tempo, mais peso)
    final daysSinceLastReview =
        DateTime.now().difference(flashcard.lastReviewed).inDays;

    // O '+1' evita que o peso seja zero se for revisado no mesmo dia
    final timeWeight = log(daysSinceLastReview + 1) + 1;

    // Combina os pesos
    return difficultyWeight * timeWeight;
  }
}
