import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:joggapp/data/model/activity_logs.dart';
import 'package:joggapp/data/model/run_model.dart';

class Database {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _storage = FirebaseStorage.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("User chưa đăng nhập");
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _actref =>
      _firestore.collection('users').doc(_uid).collection('activities');

  //Upload  route JSON lên Storage
  Future<String> _uploadRoute(List<Map<String, dynamic>> route) async {
    final filename = DateTime.now().microsecondsSinceEpoch.toString();
    final ref = _storage.ref().child('user/$_uid/routes/$filename.json');

    await ref.putString(jsonEncode(route));
    return await ref.getDownloadURL();
  }

  // Thêm Activity
  Future<void> addActivity(
    Activity_log log,
    List<Map<String, dynamic>> route,
  ) async {
    String? routeUrl;
    if (route.isNotEmpty) {
      routeUrl = await _uploadRoute(route);
    }
    final newLog = log.copyWith(routeUrl: routeUrl);
    await _actref.add(newLog.toMap());
  }

  // Realtime Stream
  Stream<List<Activity_log>> getActivity() {
    return _actref
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => Activity_log.fromFirestore(doc))
                  .toList(),
        );
  }

  // Xoá Activity
  Future<void> delActiviry(String id) async {
    await _actref.doc(id).delete();
  }

  //ssave run
  Future<void> saveRun(RunModel run) async {
    await _firestore
        .collection("users")
        .doc(_uid)
        .collection("runs")
        .add(run.toMap());
    print("RUN SAVED OK");
  }

  Future<List<RunModel>> getRuns() async {
    final snapshot =
        await _firestore.collection("users").doc(_uid).collection("runs").get();
    print("UID: $_uid");
    print("DOCS: ${snapshot.docs.length}");

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return RunModel(
        distance: data["distance"],
        time: data["time"],
        steps: data['steps'],
        route: List<Map<String, double>>.from(data["route"]),
        createdAt: (data["createdAt"] as Timestamp).toDate(),
      );
    }).toList();
  }

  Stream<List<RunModel>> getRunsStream() {
    return _firestore
        .collection("users")
        .doc(_uid)
        .collection("runs")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();

            return RunModel(
              distance: data["distance"],
              time: data["time"],
              steps: data["steps"],
              route: List<Map<String, double>>.from(data["route"]),
              createdAt: (data["createdAt"] as Timestamp).toDate(),
            );
          }).toList();
        });
  }

  Future<String> getUsername() async {
    final doc = await _firestore.collection("users").doc(_uid).get();

    if (!doc.exists) return "Guest";

    return doc.data()?["name"] ?? "Guest";
  }
}
