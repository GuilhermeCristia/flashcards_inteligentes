import 'package:flashcards_inteligentes/screens/category_screen.dart';
import 'package:flashcards_inteligentes/screens/create_flashcard_screen.dart';
import 'package:flashcards_inteligentes/screens/manage_cards_screen.dart';
import 'package:flashcards_inteligentes/screens/stats_screen.dart';
import 'package:flashcards_inteligentes/screens/study_screen.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards Inteligentes')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.style),
                label: const Text('Estudar'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (ctx) => const StudyScreen()),
                  );
                },
                style:
                    ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Criar Flashcard'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (ctx) => const CreateFlashcardScreen()),
                  );
                },
                style:
                    ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              ),
              const SizedBox(height: 16),
              // --- BOTÃO ADICIONADO ---
              ElevatedButton.icon(
                icon: const Icon(Icons.folder_open),
                label: const Text('Gerenciar Categorias'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (ctx) => const CategoryScreen()),
                  );
                },
                style:
                    ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('Gerenciar Flashcards'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (ctx) => const ManageCardsScreen()),
                  );
                },
                style:
                    ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.bar_chart),
                label: const Text('Estatísticas'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (ctx) => const StatsScreen()),
                  );
                },
                style:
                    ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
