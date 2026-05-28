import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class WeatherChart extends StatelessWidget {

  final double temperature;
  final double humidity;

  const WeatherChart({
    super.key,
    required this.temperature,
    required this.humidity,
  });

  @override
  Widget build(BuildContext context) {

    const Color temperatureColor = Colors.orange;
    const Color humidityColor = Colors.blue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 240,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
              ),
              titlesData: FlTitlesData(
                show: true,
              ),
              borderData: FlBorderData(
                show: true,
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    FlSpot(0, temperature - 3),
                    FlSpot(1, temperature),
                    FlSpot(2, temperature + 2),
                    FlSpot(3, temperature - 1),
                  ],
                  isCurved: true,
                  color: temperatureColor,
                ),
                LineChartBarData(
                  spots: [
                    FlSpot(0, humidity - 10),
                    FlSpot(1, humidity),
                    FlSpot(2, humidity + 15),
                    FlSpot(3, humidity - 5),
                  ],
                  isCurved: true,
                  color: humidityColor,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _LegendItem(
              color: temperatureColor,
              label: 'Temperatura',
            ),
            _LegendItem(
              color: humidityColor,
              label: 'Umidade',
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}
