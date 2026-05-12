import 'package:flutter/material.dart';
import 'package:joggapp/data/database/Database.dart';
import 'package:joggapp/data/model/run_model.dart';

class RunRepository extends ChangeNotifier {
  final Database _db = Database();

  List<RunModel> _runs = [];

  List<RunModel> get runs => _runs;

  /// LOAD ALL RUNS (init app)
  Future<void> loadRuns() async {
    _runs = await _db.getRuns();
    notifyListeners();
  }

  /// ADD RUN
  Future<void> addRun(RunModel run) async {
    // 1. update local ngay → UI mượt
    _runs.insert(0, run);
    notifyListeners();

    // 2. save DB (background)
    await _db.saveRun(run);
  }

  /// COMPUTED STATS

  double get todayDistance {
    final today = DateTime.now();
    return _runs
        .where(
          (r) =>
              r.createdAt.year == today.year &&
              r.createdAt.month == today.month &&
              r.createdAt.day == today.day,
        )
        .fold(0.0, (sum, r) => sum + r.distance);
  }

  double get weeklyDistance {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    return _runs
        .where((r) => r.createdAt.isAfter(startOfWeek))
        .fold(0.0, (sum, r) => sum + r.distance);
  }

  int get weeklySteps {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    return _runs
        .where((r) => r.createdAt.isAfter(startOfWeek))
        .fold(0, (sum, r) => sum + r.steps);
  }

  int get weeklyDuration {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    return _runs
        .where((r) => r.createdAt.isAfter(startOfWeek))
        .fold(0, (sum, r) => sum + r.time);
  }

  List<DateTime> get last7Days {
    final now = DateTime.now();

    return List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return DateTime(d.year, d.month, d.day);
    });
  }
}
