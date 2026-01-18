import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminAddCourseScreen extends StatefulWidget {
  const AdminAddCourseScreen({super.key});

  @override
  State<AdminAddCourseScreen> createState() => _AdminAddCourseScreenState();
}

class _AdminAddCourseScreenState extends State<AdminAddCourseScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _instructor = TextEditingController();
  final _color = TextEditingController();

  Future<void> _saveCourse() async {
    await FirebaseFirestore.instance
        .collection('courses')
        .doc(_code.text.trim())
        .set({
      'code': _code.text.trim(),
      'name': _name.text.trim(),
      'instructor': _instructor.text.trim(),
      'color': _color.text.trim(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Done ✅'),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 2),)
    );

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Course')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _code, decoration: const InputDecoration(labelText: 'Code')),
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: _instructor, decoration: const InputDecoration(labelText: 'Instructor')),
            TextField(controller: _color, decoration: const InputDecoration(labelText: 'Color hex')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveCourse,
              child: const Text('Save'),
            )
          ],
        ),
      ),
    );
  }
}
