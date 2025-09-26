import 'package:flashcards_inteligentes/providers/theme_provider.dart';
import 'package:flashcards_inteligentes/screens/category_screen.dart';
import 'package:flashcards_inteligentes/screens/create_flashcard_screen.dart';
import 'package:flashcards_inteligentes/screens/manage_cards_screen.dart';
import 'package:flashcards_inteligentes/screens/stats_screen.dart';
import 'package:flashcards_inteligentes/screens/study_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/deck_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcards Inteligentes'),
        actions: [
          IconButton(
            icon: Icon(isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            tooltip: 'Alterar Tema',
            onPressed: () {
              themeProvider.toggleTheme(!isDarkMode);
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSummaryCard(context),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildActionCard(
                context: context,
                icon: Icons.style_outlined,
                title: 'Estudar Tudo',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (ctx) => const StudyScreen()),
                ),
              ),
              _buildActionCard(
                context: context,
                icon: Icons.folder_open_outlined,
                title: 'Categorias',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (ctx) => const CategoryScreen()),
                ),
              ),
              _buildActionCard(
                context: context,
                icon: Icons.edit_note_outlined,
                title: 'Gerenciar Cards',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (ctx) => const ManageCardsScreen()),
                ),
              ),
              _buildActionCard(
                context: context,
                icon: Icons.bar_chart_outlined,
                title: 'Estatísticas',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (ctx) => const StatsScreen()),
                ),
              ),
            ],
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (ctx) => const CreateFlashcardScreen()),
          );
        },
        label: const Text('Criar Card'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Consumer<DeckProvider>(
          builder: (ctx, deckProvider, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      deckProvider.flashcards.length.toString(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Flashcards', style: theme.textTheme.bodyLarge),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      deckProvider.categories.length.toString(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Categorias', style: theme.textTheme.bodyLarge),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
