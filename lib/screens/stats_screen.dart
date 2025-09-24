import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/deck_provider.dart';
import 'package:fl_chart/fl_chart.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeckProvider>(context);
    final categories = provider.categories;

    // Lógica para calcular acertos (simplificada, pois não salvamos acertos/erros)
    // Uma melhoria seria salvar o histórico de acertos/erros em cada flashcard.
    // Por enquanto, usaremos a dificuldade como proxy.
    Map<String, double> difficultyByCategory = {};
    for (var cat in categories) {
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
      body: provider.flashcards.isEmpty
          ? const Center(child: Text('Ainda não há dados para exibir.'))
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text(
                  'Dificuldade Média por Categoria',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Text('(Menor é melhor)'),
                const SizedBox(height: 20),
                SizedBox(
                  height: 300,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 5, // Dificuldade máxima
                      barGroups: difficultyByCategory.entries.map((entry) {
                        final index =
                            categories.indexWhere((c) => c.name == entry.key);
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                                toY: entry.value,
                                width: 22,
                                color: Colors.deepPurple)
                          ],
                        );
                      }).toList(),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < categories.length) {
                                return Text(
                                    categories[index].name.substring(0, 3));
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: true)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
