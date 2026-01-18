import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';

class EventProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Event> _events = [];
  List<Event> get events => _events;

  Future<void> loadEvents() async {
    final snapshot = await _firestore
        .collection('events')
        .orderBy('date')
        .get();

    _events = snapshot.docs
        .map((doc) => Event.fromFirestore(doc.data(), doc.id))
        .toList();

    notifyListeners();
  }

  Future<void> addEvent(Event event) async {
    await _firestore.collection('events').add({
      'title': event.title,
      'courseCode': event.courseCode,
      'type': event.type,
      'date': Timestamp.fromDate(event.date),
      'time': event.time,
      'location': event.location,
    });

    await loadEvents();
  }
}
