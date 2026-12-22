import 'package:flutter/material.dart';

/// Gráfico de barras horizontais com os gastos por categoria.
///
/// Desenhado com widgets comuns (sem pacote de gráficos), para o app não
/// depender de nenhuma biblioteca de charts.
class CategoryChart extends StatelessWidget {
  final Map<String, double> data;

  const CategoryChart({super.key, required this.data});

  static const _colors = [
    Colors.orange,
    Colors.blue,
    Colors.brown,
    Colors.pink,
    Colors.teal,
    Colors.purple,
    Colors.grey,
    Colors.green,
    Colors.red,
  ];

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final max = entries.isEmpty ? 1.0 : entries.first.value;
    final total = entries.fold(0.0, (sum, e) => sum + e.value);

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    entries[i].key,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: entries[i].value / max,
                    color: _colors[i % _colors.length],
                    backgroundColor:
                        _colors[i % _colors.length].withValues(alpha: 0.2),
                    minHeight: 12,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 64,
                  child: Text(
                    total > 0
                        ? '${(entries[i].value / total * 100).toStringAsFixed(0)}%'
                        : '0%',
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
