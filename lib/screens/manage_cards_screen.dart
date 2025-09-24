import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/deck_provider.dart';

class ManageCardsScreen extends StatelessWidget {
  const ManageCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeckProvider>(context);
    final flashcards = provider.flashcards;

    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciar Flashcards')),
      body: flashcards.isEmpty
          ? const Center(child: Text('Você ainda não criou nenhum flashcard.'))
          : ListView.builder(
              itemCount: flashcards.length,
              itemBuilder: (ctx, index) {
                final card = flashcards[index];
                return Dismissible(
                  key: ValueKey(card.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    provider.deleteFlashcard(card.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Flashcard "${card.question}" apagado.')),
                    );
                  },
                  child: ListTile(
                    title: Text(card.question),
                    subtitle: Text(card.answer),
                  ),
                );
              },
            ),
    );
  }
}
