import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String title;
  final String courseCode;
  final String type;
  final DateTime date;
  final String? time;
  final String? location;

  Event({
    required this.id,
    required this.title,
    required this.courseCode,
    required this.type,
    required this.date,
    this.time,
    this.location,
  });

  factory Event.fromFirestore(Map<String, dynamic> data, String id) {
    return Event(
      id: id,
      title: data['title'],
      courseCode: data['courseCode'],
      type: data['type'],
      date: (data['date'] as Timestamp).toDate(),
      time: data['time'],
      location: data['location'],
    );
  }
}


final List<Event> mockEvents = [
  Event(
    id: '1',
    title: 'Intro to Algorithms',
    courseCode: 'CS101',
    type: 'Lecture',
    date: DateTime(2026, 1, 17),
    time: '10:20 AM',
    location: 'Room 301',
  ),
  Event(
    id: '2',
    title: 'Calculus II Exam',
    courseCode: 'MATH201',
    type: 'Exam',
    date: DateTime(2026, 1, 25),
    time: '2:00 PM',
    location: 'Auditorium A',
  ),
  Event(
    id: '3',
    title: 'Physics Lab',
    courseCode: 'PHYS101',
    type: 'Lecture',
    date: DateTime(2026, 1, 20),
    time: '1:00 PM',
    location: 'Lab 102',
  ),
];
