import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course.dart';

class CourseProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Course> _courses = [];
  List<Course> get courses => _courses;

  Future<void> loadCourses(String userId) async {
    final userDoc =
        await _firestore.collection('users').doc(userId).get();

    final subscribedCourses =
        List<String>.from(userDoc.data()?['subscribedCourses'] ?? []);

    final snapshot = await _firestore.collection('courses').get();

    _courses = snapshot.docs.map((doc) {
      return Course.fromFirestore(
        doc.data(),
        doc.id,
        subscribedCourses,
      );
    }).toList();

    notifyListeners();
  }

  Future<void> toggleSubscription(
    String userId,
    String courseCode,
    bool subscribe,
  ) async {
    final ref = _firestore.collection('users').doc(userId);

    if (subscribe) {
      await ref.update({
        'subscribedCourses': FieldValue.arrayUnion([courseCode])
      });
    } else {
      await ref.update({
        'subscribedCourses': FieldValue.arrayRemove([courseCode])
      });
    }

    await loadCourses(userId);
  }
}
