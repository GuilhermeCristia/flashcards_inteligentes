import 'dart:async';
import 'dart:io';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/flashcard.dart';
import '../providers/deck_provider.dart';
import '../services/revision_service.dart';
import '../widgets/empty_state_widget.dart';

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
  FeedbackState _feedbackState = FeedbackState.none;
  final GlobalKey<FlipCardState> _cardKey = GlobalKey<FlipCardState>();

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
        _feedbackState = FeedbackState.none;
        if (_cardKey.currentState != null && !_cardKey.currentState!.isFront) {
          _cardKey.currentState!.toggleCard();
        }
      } else {
        _currentIndex = -1;
      }
    });
  }

  void _processAnswer(bool wasCorrect) {
    HapticFeedback.mediumImpact();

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
        body: const EmptyStateWidget(
          icon: Icons.school_outlined,
          title: 'Nenhum Card Para Estudar',
          message:
              'Não há flashcards para começar. Crie novos cards para vê-los aqui!',
        ),
      );
    }
    if (_currentIndex == -1) {
      return _buildEndScreen();
    }

    final currentCard = _studyQueue[_currentIndex];
    final progressValue = (_currentIndex + 1) / _studyQueue.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Card ${_currentIndex + 1} de ${_studyQueue.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: progressValue,
            backgroundColor: Colors.teal.withOpacity(0.2),
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: FlipCard(
                      key: _cardKey,
                      flipOnTouch: currentCard.type == FlashcardType.classic &&
                          _feedbackState == FeedbackState.none,
                      onFlipDone: (isFront) {
                        setState(() {});
                      },
                      front: _buildCardFace(currentCard, isFront: true),
                      back: _buildCardFace(currentCard, isFront: false),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_feedbackState == FeedbackState.none)
                    currentCard.type == FlashcardType.classic
                        ? _buildClassicAnswerArea()
                        : _buildMultipleChoiceAnswerArea(currentCard),
                ],
              ),
            ),
            if (_feedbackState != FeedbackState.none) _buildFeedbackOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardFace(Flashcard card, {required bool isFront}) {
    final textToShow = isFront ? card.question : card.answer;
    final imagePathToShow = isFront ? card.imagePath : null;

    return Card(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imagePathToShow != null && imagePathToShow.isNotEmpty)
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.file(File(imagePathToShow)),
                  ),
                ),
              ),
            Expanded(
              flex: 2,
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    textToShow,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
            ),
            if (isFront && card.type == FlashcardType.classic)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text("Toque para virar",
                    style: TextStyle(color: Colors.grey.shade600)),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildClassicAnswerArea() {
    if (_cardKey.currentState == null || _cardKey.currentState!.isFront) {
      return const SizedBox(height: 150);
    }

    return SizedBox(
      height: 150,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Acertei')),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMultipleChoiceAnswerArea(Flashcard card) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(card.options.length, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: ElevatedButton(
            child: Text(card.options[index], textAlign: TextAlign.center),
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
