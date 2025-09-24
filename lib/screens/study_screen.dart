import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/flashcard.dart';
import '../providers/deck_provider.dart';
import '../services/revision_service.dart';

enum FeedbackState { none, correct, incorrect }

class StudyScreen extends StatefulWidget {
  final String? categoryId;

  const StudyScreen({super.key, this.categoryId});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  late List<Flashcard> _studyQueue;
  int _currentIndex = 0;
  bool _isAnswerVisible = false;
  FeedbackState _feedbackState = FeedbackState.none;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<DeckProvider>(context, listen: false);
    List<Flashcard> flashcardsToStudy;

    if (widget.categoryId != null) {
      flashcardsToStudy = provider.getFlashcardsForCategory(widget.categoryId!);
    } else {
      flashcardsToStudy = provider.flashcards;
    }

    _studyQueue = RevisionService.getStudyQueue(flashcardsToStudy);
  }

  void _showNextCard() {
    setState(() {
      if (_currentIndex < _studyQueue.length - 1) {
        _currentIndex++;
        _isAnswerVisible = false;
        _feedbackState = FeedbackState.none;
      } else {
        _currentIndex = -1;
      }
    });
  }

  void _processAnswer(bool wasCorrect) {
    Provider.of<DeckProvider>(context, listen: false)
        .updateFlashcardReview(_studyQueue[_currentIndex].id, wasCorrect);

    setState(() {
      _feedbackState =
          wasCorrect ? FeedbackState.correct : FeedbackState.incorrect;
    });

    Timer(const Duration(milliseconds: 1500), _showNextCard);
  }

  @override
  Widget build(BuildContext context) {
    if (_studyQueue.isEmpty) {
      return Scaffold(
          appBar: AppBar(title: const Text('Modo de Estudo')),
          body: const Center(
              child: Text('Não há flashcards para estudar nesta categoria.')));
    }

    if (_currentIndex == -1) {
      return _buildEndScreen();
    }

    final currentCard = _studyQueue[_currentIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Modo de Estudo')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (currentCard.imagePath != null &&
                              currentCard.imagePath!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: Image.file(File(currentCard.imagePath!)),
                              ),
                            ),
                          Text(
                            _isAnswerVisible &&
                                    currentCard.type == FlashcardType.classic
                                ? currentCard.answer
                                : currentCard.question,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_feedbackState == FeedbackState.none)
                  SizedBox(
                    height: 150,
                    child: currentCard.type == FlashcardType.classic
                        ? _buildClassicAnswerArea()
                        : _buildMultipleChoiceAnswerArea(currentCard),
                  ),
              ],
            ),
          ),
          if (_feedbackState != FeedbackState.none) _buildFeedbackOverlay(),
        ],
      ),
    );
  }

  // O resto da tela (_buildClassicAnswerArea, _buildMultipleChoiceAnswerArea, _buildFeedbackOverlay, _buildEndScreen)
  // continua o mesmo da versão anterior.

  Widget _buildClassicAnswerArea() {
    if (!_isAnswerVisible) {
      return Center(
        child: ElevatedButton(
          onPressed: () => setState(() => _isAnswerVisible = true),
          child: const Text('Mostrar Resposta'),
        ),
      );
    }
    return Column(
      children: [
        const Text('Você acertou?', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            ElevatedButton(
                onPressed: () => _processAnswer(false),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Errei')),
            ElevatedButton(
                onPressed: () => _processAnswer(true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('Acertei')),
          ],
        )
      ],
    );
  }

  Widget _buildMultipleChoiceAnswerArea(Flashcard card) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(card.options.length, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: ElevatedButton(
            child: Text(card.options[index]),
            onPressed: () {
              final wasCorrect = card.options[index] == card.answer;
              _processAnswer(wasCorrect);
            },
          ),
        );
      }),
    );
  }

  Widget _buildFeedbackOverlay() {
    final isCorrect = _feedbackState == FeedbackState.correct;
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? Colors.greenAccent : Colors.redAccent,
              size: 100,
            ),
            const SizedBox(height: 20),
            Text(
              isCorrect ? 'Correto!' : 'Incorreto!',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEndScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('Fim da Sessão')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Sessão de estudos finalizada!',
                style: TextStyle(fontSize: 22)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Voltar ao Início'),
            )
          ],
        ),
      ),
    );
  }
}
