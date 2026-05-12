import 'dart:async';

import 'package:flutter/material.dart';
import 'package:joggapp/data/database/Database.dart';
import 'package:joggapp/data/model/run_model.dart';

class StatsViewModel extends ChangeNotifier {
  final Database _db = Database();

  List<RunModel> runs = [];

  StreamSubscription? _sub;

  void listenRuns() {
    _db.getRunsStream().listen((data) {
      runs = data;
      notifyListeners();
    });
  }

  ///  TOTAL
  double get totalDistance => runs.fold(0.0, (sum, r) => sum + r.distance);

  int get totalSteps => runs.fold(0, (sum, r) => sum + r.steps);

  int get totalTime => runs.fold(0, (sum, r) => sum + r.time);

  ///  GROUP BY DAY
  Map<DateTime, double> get distanceByDay {
    final map = <DateTime, double>{};

    for (var run in runs) {
      final day = DateTime(
        run.createdAt.year,
        run.createdAt.month,
        run.createdAt.day,
      );

      map[day] = (map[day] ?? 0) + run.distance;
    }

    return map;
  }

  Map<DateTime, int> get stepsByDay {
    final map = <DateTime, int>{};

    for (var run in runs) {
      final day = DateTime(
        run.createdAt.year,
        run.createdAt.month,
        run.createdAt.day,
      );

      map[day] = (map[day] ?? 0) + run.steps;
    }

    return map;
  }

  Map<DateTime, int> get timeByDay {
    final map = <DateTime, int>{};

    for (var run in runs) {
      final day = DateTime(
        run.createdAt.year,
        run.createdAt.month,
        run.createdAt.day,
      );

      map[day] = (map[day] ?? 0) + run.time;
    }

    return map;
  }
}
