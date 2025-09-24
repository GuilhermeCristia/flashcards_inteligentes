import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/category.dart';
import '../providers/deck_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeckProvider>(context);

    if (provider.flashcards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Estatísticas')),
        body: const Center(child: Text('Ainda não há dados para exibir.')),
      );
    }

    // --- Lógica de cálculo para os gráficos ---
    final totalCards = provider.flashcards.length;
    final totalCategories = provider.categories.length;
    final averageDifficulty = totalCards > 0
        ? provider.flashcards
                .map((c) => c.difficultyLevel)
                .reduce((a, b) => a + b) /
            totalCards
        : 0.0;

    final Map<Category, int> cardsByCategory = {};
    for (var category in provider.categories) {
      final count = provider.getFlashcardsForCategory(category.id).length;
      if (count > 0) {
        cardsByCategory[category] = count;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Estatísticas')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Card de Resumo
          _buildSummaryCard(totalCards, totalCategories, averageDifficulty),
          const SizedBox(height: 24),

          // Gráfico de Pizza
          Text('Flashcards por Categoria',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: cardsByCategory.entries.map((entry) {
                  final categoryName = entry.key.name;
                  final categoryValue = entry.value.toDouble();
                  final colorIndex = provider.categories.indexOf(entry.key);

                  return PieChartSectionData(
                    color:
                        Colors.primaries[colorIndex % Colors.primaries.length],
                    value: categoryValue,
                    title: '${entry.value}',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8.0,
            alignment: WrapAlignment.center,
            children: cardsByCategory.entries.map((entry) {
              final categoryName = entry.key.name;
              final colorIndex = provider.categories.indexOf(entry.key);
              return Chip(
                avatar: CircleAvatar(
                  backgroundColor:
                      Colors.primaries[colorIndex % Colors.primaries.length],
                  child: const SizedBox(),
                ),
                label: Text(categoryName),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
      int totalCards, int totalCategories, double averageDifficulty) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem('Total de Cards', '$totalCards'),
            _buildSummaryItem('Categorias', '$totalCategories'),
            _buildSummaryItem(
                'Dificuldade Média', averageDifficulty.toStringAsFixed(1)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(title, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }
}
