import 'package:cloud_firestore/cloud_firestore.dart';

class RunModel {
  final double distance;
  final int steps;
  final int time;
  final List<Map<String, double>> route;
  final DateTime createdAt;

  RunModel({
    required this.distance,
    required this.steps,
    required this.time,
    required this.route,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "distance": distance,
      "steps": steps,
      "time": time,
      "route": route,
      "createdAt": Timestamp.fromDate(createdAt),
    };
  }
}
