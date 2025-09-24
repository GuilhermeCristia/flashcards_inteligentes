import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category.dart';
import '../models/flashcard.dart';

class DeckProvider with ChangeNotifier {
  final Box<Category> _categoryBox = Hive.box<Category>('categories');
  final Box<Flashcard> _flashcardBox = Hive.box<Flashcard>('flashcards');

  List<Category> _categories = [];
  List<Flashcard> _flashcards = [];

  DeckProvider() {
    _loadData();
  }

  List<Category> get categories => _categories;
  List<Flashcard> get flashcards => _flashcards;

  void _loadData() {
    _categories = _categoryBox.values.toList();
    _flashcards = _flashcardBox.values.toList();
    notifyListeners();
  }

  // --- Operações de Categoria ---
  Future<void> addCategory(String name) async {
    final newCategory = Category(name: name);
    await _categoryBox.put(newCategory.id, newCategory);
    _categories.add(newCategory);
    notifyListeners();
  }

  Future<void> deleteCategory(String categoryId) async {
    // Passo 1: Encontrar e apagar todos os flashcards associados a esta categoria
    final flashcardsToDelete =
        _flashcards.where((fc) => fc.categoryId == categoryId).toList();

    for (var card in flashcardsToDelete) {
      await _flashcardBox.delete(card.id);
    }
    _flashcards.removeWhere((fc) => fc.categoryId == categoryId);

    // Passo 2: Apagar a categoria
    await _categoryBox.delete(categoryId);
    _categories.removeWhere((cat) => cat.id == categoryId);

    // Passo 3: Notificar a UI
    notifyListeners();
  }

  // --- Operações de Flashcard ---
  Future<void> addFlashcard(Flashcard flashcard) async {
    await _flashcardBox.put(flashcard.id, flashcard);
    _flashcards.add(flashcard);
    notifyListeners();
  }

  Future<void> deleteFlashcard(String id) async {
    await _flashcardBox.delete(id);
    _flashcards.removeWhere((fc) => fc.id == id);
    notifyListeners();
  }

  // Lógica da revisão inteligente
  Future<void> updateFlashcardReview(String id, bool wasCorrect) async {
    final flashcard = _flashcardBox.get(id);
    if (flashcard == null) return;

    if (wasCorrect) {
      // Se acertou, diminui a dificuldade (mínimo 1)
      flashcard.difficultyLevel = max(1, flashcard.difficultyLevel - 1);
    } else {
      // Se errou, aumenta a dificuldade (máximo 5)
      flashcard.difficultyLevel = min(5, flashcard.difficultyLevel + 1);
    }

    flashcard.lastReviewed = DateTime.now();
    await flashcard.save(); // Salva a atualização no Hive

    // Atualiza a lista local
    final index = _flashcards.indexWhere((fc) => fc.id == id);
    if (index != -1) {
      _flashcards[index] = flashcard;
    }

    notifyListeners();
  }

  List<Flashcard> getFlashcardsForCategory(String categoryId) {
    return _flashcards.where((fc) => fc.categoryId == categoryId).toList();
  }
}
