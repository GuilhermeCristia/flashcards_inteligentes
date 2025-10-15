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
  Future<void> addCategory(Category category) async {
    await _categoryBox.put(category.id, category);
    _categories.add(category);
    notifyListeners();
  }

  Future<void> updateCategory(Category categoryToUpdate) async {
    await _categoryBox.put(categoryToUpdate.id, categoryToUpdate);
    final index = _categories.indexWhere((c) => c.id == categoryToUpdate.id);
    if (index != -1) {
      _categories[index] = categoryToUpdate;
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    final flashcardsToDelete =
        _flashcards.where((fc) => fc.categoryId == categoryId).toList();

    for (var card in flashcardsToDelete) {
      await _flashcardBox.delete(card.id);
    }
    _flashcards.removeWhere((fc) => fc.categoryId == categoryId);

    await _categoryBox.delete(categoryId);
    _categories.removeWhere((cat) => cat.id == categoryId);

    notifyListeners();
  }

  // --- Operações de Flashcard ---
  Future<void> addFlashcard(Flashcard flashcard) async {
    await _flashcardBox.put(flashcard.id, flashcard);
    _flashcards.add(flashcard);
    notifyListeners();
  }

  Future<void> addMultipleFlashcards(List<Flashcard> cards) async {
    final Map<String, Flashcard> cardMap = {
      for (var card in cards) card.id: card
    };
    await _flashcardBox.putAll(cardMap);
    _flashcards.addAll(cards);
    notifyListeners();
  }

  Future<void> updateFlashcard(Flashcard cardToUpdate) async {
    await _flashcardBox.put(cardToUpdate.id, cardToUpdate);
    final index = _flashcards.indexWhere((fc) => fc.id == cardToUpdate.id);
    if (index != -1) {
      _flashcards[index] = cardToUpdate;
      notifyListeners();
    }
  }

  Future<void> deleteFlashcard(String id) async {
    await _flashcardBox.delete(id);
    _flashcards.removeWhere((fc) => fc.id == id);
    notifyListeners();
  }

  Future<void> updateFlashcardReview(String id, bool wasCorrect) async {
    final flashcard = _flashcardBox.get(id);
    if (flashcard == null) return;

    if (wasCorrect) {
      flashcard.difficultyLevel = max(1, flashcard.difficultyLevel - 1);
      flashcard.timesCorrect++;
    } else {
      flashcard.difficultyLevel = min(5, flashcard.difficultyLevel + 1);
      flashcard.timesIncorrect++;
    }

    flashcard.lastReviewed = DateTime.now();
    await flashcard.save();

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
