import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:joggapp/data/database/Database.dart';
import 'package:joggapp/data/model/run_model.dart';
import 'package:joggapp/data/responsive/run_responsitory.dart';
import 'package:joggapp/data/services/location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmap;
import 'package:provider/provider.dart';

class RunViewModel extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final Database _db = Database();
  gmap.LatLng? currentLocation;
  List<gmap.LatLng> route = [];
  double totalDistance = 0;
  double get distance => totalDistance;

  int totalSteps = 0;
  int get steps => totalSteps;

  bool isRecording = false;
  bool isPaused = false;

  Stopwatch stopwatch = Stopwatch();
  StreamSubscription<Position>? _positionStream;

  // START
  Future<void> start() async {
    bool hasPermission = await _locationService.handlePermission();
    if (!hasPermission) return;
    print("hasPermission: $hasPermission");
    isRecording = true;
    isPaused = false;
    route.clear();
    totalDistance = 0;
    totalSteps = 0;

    stopwatch.reset();
    stopwatch.start();

    _positionStream = _locationService.getPositionStream().listen((pos) {
      if (isPaused) return;

      gmap.LatLng point = gmap.LatLng(pos.latitude, pos.longitude);
      // cập nhật current location
      currentLocation = point;

      if (route.isNotEmpty) {
        double d = Geolocator.distanceBetween(
          route.last.latitude,
          route.last.longitude,
          point.latitude,
          point.longitude,
        );

        // lọc nhiễu GPS
        if (d > 2) {
          totalDistance += d;
          int step = (d / 0.75).round();
          totalSteps += step;
          route.add(point);
        }
      } else {
        route.add(point);
      }
      notifyListeners();
    });
  }

  // PAUSE
  void pause() {
    isPaused = true;
    stopwatch.stop();
    notifyListeners();
  }

  // RESUME
  void resume() {
    isPaused = false;
    stopwatch.start();
    notifyListeners();
  }

  // STOP + SAVE
  Future<void> stop(BuildContext context) async {
    try {
      await _positionStream?.cancel();
    } catch (e) {
      print("Cancel stream error: $e");
    }

    stopwatch.stop();

    isRecording = false;
    isPaused = false;

    final run = RunModel(
      distance: totalDistance,
      steps: totalSteps,
      time: stopwatch.elapsed.inSeconds,
      route: route.map((e) => {"lat": e.latitude, "lng": e.longitude}).toList(),
      createdAt: DateTime.now(),
    );

    await context.read<RunRepository>().addRun(run);
    notifyListeners();
  }

  String get pace {
    if (totalDistance == 0) return "0";

    double km = totalDistance / 1000;
    double minutes = stopwatch.elapsed.inSeconds / 60;

    double pace = minutes / km;

    int min = pace.floor();
    int sec = ((pace - min) * 60).round();

    return "$min:${sec.toString().padLeft(2, '0')} min/km";
  }

  String get time {
    final minutes = stopwatch.elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds = (stopwatch.elapsed.inSeconds % 60).toString().padLeft(
      2,
      '0',
    );

    return "$minutes:$seconds";
  }
}
