import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class TopSellingBarChart extends StatelessWidget {
  final List<MapEntry<String, int>> data;

  const TopSellingBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text("No sales data."),
      );
    }

    return AspectRatio(
      aspectRatio: 1.4,
      child: BarChart(
        BarChartData(
          barGroups: [
            for (int i = 0; i < data.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: data[i].value.toDouble(),
                    width: 18,
                    color: Colors.blueAccent,
                  ),
                ],
              ),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= data.length) return const SizedBox();

                  return Transform.rotate(
                    angle: -0.7,
                    child: Text(
                      data[index].key,
                      style: const TextStyle(fontSize: 11),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                  showTitles: true, reservedSize: 40),
            ),
          ),
        ),
      ),
    );
  }
}
