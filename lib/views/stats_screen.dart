import 'package:flutter/material.dart';
import 'package:joggapp/data/responsive/run_responsitory.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

enum StatsType { distance, steps, time }

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsType selected = StatsType.distance;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RunRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text("Statistics")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// TAB
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _tab("Distance", StatsType.distance),
                _tab("Steps", StatsType.steps),
                _tab("Time", StatsType.time),
              ],
            ),

            const SizedBox(height: 20),

            /// VALUE
            Text(
              _getMainValue(repo),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            /// CHART
            Expanded(child: LineChart(_buildChart(repo))),
          ],
        ),
      ),
    );
  }

  Widget _tab(String text, StatsType type) {
    return GestureDetector(
      onTap: () => setState(() => selected = type),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          color: selected == type ? Colors.blue : Colors.grey,
        ),
      ),
    );
  }

  // MAIN VALUE
  String _getMainValue(RunRepository repo) {
    switch (selected) {
      case StatsType.steps:
        return "${repo.weeklySteps} steps";

      case StatsType.time:
        return "${(repo.weeklyDuration / 60).toStringAsFixed(0)} min";

      case StatsType.distance:
        return "${(repo.weeklyDistance / 1000).toStringAsFixed(2)} km";
    }
  }

  // CHART
  LineChartData _buildChart(RunRepository repo) {
    final days = repo.last7Days;

    return LineChartData(
      lineBarsData: [
        LineChartBarData(
          isCurved: true,
          dotData: FlDotData(show: true),
          spots: List.generate(days.length, (i) {
            final day = days[i];

            double value = 0;

            final runsOfDay = repo.runs.where((r) {
              final d = DateTime(
                r.createdAt.year,
                r.createdAt.month,
                r.createdAt.day,
              );
              return d == day;
            });

            switch (selected) {
              case StatsType.steps:
                value = runsOfDay.fold(0, (s, r) => s + r.steps).toDouble();
                break;

              case StatsType.time:
                value = runsOfDay.fold(0, (s, r) => s + r.time) / 60;
                break;

              case StatsType.distance:
                value = runsOfDay.fold(0.0, (s, r) => s + r.distance) / 1000;
                break;
            }

            return FlSpot(i.toDouble(), value);
          }),
        ),
      ],
    );
  }
}
