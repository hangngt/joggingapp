import 'package:cloud_firestore/cloud_firestore.dart';

class Activity_log {
  final String? id;
  final DateTime date;
  final int duration;
  final double distance;
  final int stepCount;
  final double avgPace;
  final String? routeUrl;

  Activity_log({
    this.id,
    required this.date,
    required this.duration,
    required this.distance,
    required this.stepCount,
    required this.avgPace,
    this.routeUrl,
  });

  //TO MAP
  Map<String, dynamic> toMap() => {
    'date': Timestamp.fromDate(date),
    'duration': duration,
    'distance': distance,
    'stepCount': stepCount,
    'avgPace': avgPace,
    'routeUrl': routeUrl,
  };

  //  FROM FIRESTORE
  factory Activity_log.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Activity_log(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      duration: data['duration'] ?? 0,
      distance: (data['distance'] as num?)?.toDouble() ?? 0.0,
      stepCount: data['stepCount'] ?? 0,
      avgPace: (data['avgPace'] as num?)?.toDouble() ?? 0.0,
      routeUrl: data['routeUrl'],
    );
  }

  // COPY
  Activity_log copyWith({
    String? id,
    DateTime? date,
    int? duration,
    double? distance,
    int? stepCount,
    double? avgPace,
    String? routeUrl,
  }) {
    return Activity_log(
      id: id ?? this.id,
      date: date ?? this.date,
      duration: duration ?? this.duration,
      distance: distance ?? this.distance,
      stepCount: stepCount ?? this.stepCount,
      avgPace: avgPace ?? this.avgPace,
      routeUrl: routeUrl ?? this.routeUrl,
    );
  }

  //  FORMAT
  String get formattedDuration {
    final h = (duration ~/ 3600).toString().padLeft(2, '0');
    final m = ((duration % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (duration % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String get formattedDistance => '${(distance / 1000).toStringAsFixed(2)} km';

  String get formattedPace => '${avgPace.toStringAsFixed(1)} km/h';

  String get formattedDate =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';

  String get formattedTime =>
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}
