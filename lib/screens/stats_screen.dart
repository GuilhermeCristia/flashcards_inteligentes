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

    return Scaffold(
      appBar: AppBar(title: const Text('Estatísticas')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSummaryCard(totalCards, totalCategories),
          const SizedBox(height: 24),
          Text('Desempenho Geral',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                barGroups: [
                  _buildBarGroupData(0, totalCorrect.toDouble(), Colors.green),
                  _buildBarGroupData(1, totalIncorrect.toDouble(), Colors.red),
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
          const SizedBox(height: 24),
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
