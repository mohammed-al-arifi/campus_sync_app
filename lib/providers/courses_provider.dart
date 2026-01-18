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

  Future<void> updateCourse(String courseId, Map<String, dynamic> updates) async {
    await _firestore.collection('courses').doc(courseId).update(updates);
    // Reload courses but we don't have userId here, so we'll need to handle this differently
    // For now, just notify listeners - caller should reload
    notifyListeners();
  }

  Future<void> deleteCourse(String courseId, String? userId) async {
    await _firestore.collection('courses').doc(courseId).delete();
    _courses.removeWhere((course) => course.id == courseId);
    // Reload courses if userId is provided
    if (userId != null) {
      await loadCourses(userId);
    } else {
      notifyListeners();
    }
  }
}
