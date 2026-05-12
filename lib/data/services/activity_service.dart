import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:joggapp/data/model/activity_logs.dart';

class ActivityService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  /// Save activity
  Future<void> saveActivity(Activity_log activity) async {
    await _db
        .collection("users")
        .doc(uid)
        .collection("activities")
        .add(activity.toMap());
  }

  /// Get activities
  Stream<List<Activity_log>> getActivities() {
    return _db
        .collection("users")
        .doc(uid)
        .collection("activities")
        .orderBy("date", descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => Activity_log.fromFirestore(doc))
                  .toList(),
        );
  }

  /// Delete
  Future<void> deleteActivity(String id) async {
    await _db
        .collection("users")
        .doc(uid)
        .collection("activities")
        .doc(id)
        .delete();
  }
}
