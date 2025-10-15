import 'package:flashcards_inteligentes/models/category.dart';
import 'package:flashcards_inteligentes/models/flashcard.dart';
import 'package:flashcards_inteligentes/providers/deck_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReviewGeneratedCardsScreen extends StatefulWidget {
  final List<Map<String, String>> generatedPairs;

  const ReviewGeneratedCardsScreen({super.key, required this.generatedPairs});

  @override
  State<ReviewGeneratedCardsScreen> createState() =>
      _ReviewGeneratedCardsScreenState();
}

class _ReviewGeneratedCardsScreenState
    extends State<ReviewGeneratedCardsScreen> {
  late List<bool> _selectedCards;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _selectedCards = List<bool>.filled(widget.generatedPairs.length, true);
  }

  void _saveSelectedCards() {
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione uma categoria.')),
      );
      return;
    }

    final List<Flashcard> cardsToSave = [];
    for (int i = 0; i < widget.generatedPairs.length; i++) {
      if (_selectedCards[i]) {
        final pair = widget.generatedPairs[i];
        cardsToSave.add(
          Flashcard(
            question: pair['pergunta']!,
            answer: pair['resposta']!,
            categoryId: _selectedCategoryId!,
          ),
        );
      }
    }

    if (cardsToSave.isNotEmpty) {
      Provider.of<DeckProvider>(context, listen: false)
          .addMultipleFlashcards(cardsToSave);

      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhum card selecionado para salvar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deckProvider = Provider.of<DeckProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Revisar Cards Gerados'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DropdownButtonFormField<String>(
              value: _selectedCategoryId,
              hint: const Text('Salvar na categoria...'),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: deckProvider.categories.map((Category category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedCategoryId = value),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: widget.generatedPairs.length,
              itemBuilder: (ctx, index) {
                final pair = widget.generatedPairs[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: CheckboxListTile(
                    value: _selectedCards[index],
                    onChanged: (value) {
                      setState(() {
                        _selectedCards[index] = value!;
                      });
                    },
                    title: Text(pair['pergunta']!,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                      child: Text(pair['resposta']!),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _saveSelectedCards,
              child: const Text('Salvar Cards Selecionados'),
            ),
          )
        ],
      ),
    );
  }
}
