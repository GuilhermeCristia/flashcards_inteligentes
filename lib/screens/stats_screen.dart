import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/category.dart';
import '../providers/deck_provider.dart';
import '../widgets/empty_state_widget.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeckProvider>(context);
    final theme = Theme.of(context);

    if (provider.flashcards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Estatísticas')),
        body: const EmptyStateWidget(
          icon: Icons.bar_chart_outlined,
          title: 'Sem Dados',
          message:
              'Estude alguns flashcards para começar a gerar estatísticas de desempenho.',
        ),
      );
    }

    final totalCards = provider.flashcards.length;
    final totalCategories = provider.categories.length;

    final totalCorrect =
        provider.flashcards.fold(0, (sum, card) => sum + card.timesCorrect);
    final totalIncorrect =
        provider.flashcards.fold(0, (sum, card) => sum + card.timesIncorrect);

    final Map<Category, int> cardsByCategory = {};
    for (var category in provider.categories) {
      final count = provider.getFlashcardsForCategory(category.id).length;
      if (count > 0) {
        cardsByCategory[category] = count;
      }
    }

    final Map<String, double> difficultyByCategory = {};
    for (var cat in provider.categories) {
      final cards = provider.getFlashcardsForCategory(cat.id);
      if (cards.isNotEmpty) {
        double totalDifficulty = cards
            .map((c) => c.difficultyLevel)
            .reduce((a, b) => a + b)
            .toDouble();
        difficultyByCategory[cat.name] = totalDifficulty / cards.length;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Estatísticas')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSummaryCard(totalCards, totalCategories),
          const SizedBox(height: 32),

          // Gráfico de Desempenho (Acertos vs. Erros)
          Text('Desempenho Geral', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                barGroups: [
                  _buildBarGroupData(
                      0, totalCorrect.toDouble(), Colors.green.shade400),
                  _buildBarGroupData(
                      1, totalIncorrect.toDouble(), Colors.red.shade400),
                ],
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        switch (value.toInt()) {
                          case 0:
                            return const Text('Acertos');
                          case 1:
                            return const Text('Erros');
                          default:
                            return const Text('');
                        }
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 32),

          Text('Dificuldade Média por Categoria',
              style: theme.textTheme.headlineSmall),
          const Text('(Quanto menor a barra, melhor seu desempenho)'),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 5,
                barGroups: difficultyByCategory.entries.map((entry) {
                  final index = provider.categories
                      .indexWhere((c) => c.name == entry.key);
                  return _buildBarGroupData(
                      index, entry.value, theme.colorScheme.secondary);
                }).toList(),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < provider.categories.length) {
                          String name = provider.categories[index].name;
                          return Text(
                              name.length > 5 ? name.substring(0, 3) : name);
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 28)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Gráfico de Pizza
          Text('Flashcards por Categoria',
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: cardsByCategory.entries.map((entry) {
                  final categoryValue = entry.value.toDouble();
                  final colorIndex = provider.categories.indexOf(entry.key);

                  return PieChartSectionData(
                    color: Colors
                        .primaries[colorIndex % Colors.primaries.length]
                        .withOpacity(0.7),
                    value: categoryValue,
                    title: '${entry.value}',
                    radius: 60,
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
                  backgroundColor: Colors
                      .primaries[colorIndex % Colors.primaries.length]
                      .withOpacity(0.7),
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

  BarChartGroupData _buildBarGroupData(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 40,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(int totalCards, int totalCategories) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem('Total de Cards', '$totalCards'),
            _buildSummaryItem('Categorias', '$totalCategories'),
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
