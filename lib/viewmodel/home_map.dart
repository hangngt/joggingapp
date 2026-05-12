import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:joggapp/data/database/Database.dart';
import 'package:latlong2/latlong.dart';

class HomeMap extends ChangeNotifier {
  final Database _db = Database();

  LatLng? currentLocation;

  double weeklyDistance = 0;
  int weeklyDuration = 0;
  int weeklySteps = 0;
  double todayDistance = 0;
  int todaySteps = 0;
  int todayTime = 0;

  // init
  Future<void> init() async {
    await fetchInitLocation();
    await loadWeekly();
  }

  // lấy location hiện tại (chỉ để hiển thị map home)
  Future<void> fetchInitLocation() async {
    final pos = await Geolocator.getCurrentPosition();
    currentLocation = LatLng(pos.latitude, pos.longitude);
    notifyListeners();
  }

  // load data từ Firebase
  Future<void> loadWeekly() async {
    final runs = await _db.getRuns();

    weeklyDistance = 0;
    weeklySteps = 0;
    weeklyDuration = 0;

    todayDistance = 0;
    todaySteps = 0;
    todayTime = 0;

    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    for (var run in runs) {
      // WEEK
      if (run.createdAt.isAfter(sevenDaysAgo)) {
        weeklyDistance += run.distance;
        weeklySteps += run.steps;
        weeklyDuration += run.time;
      }

      // TODAY
      if (run.createdAt.day == now.day &&
          run.createdAt.month == now.month &&
          run.createdAt.year == now.year) {
        todayDistance += run.distance;
        todaySteps += run.steps;
        todayTime += run.time;
      }
    }

    notifyListeners();
  }
}
