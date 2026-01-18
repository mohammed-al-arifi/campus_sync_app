import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event.dart';
// import '../models/course.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';
import '../providers/courses_provider.dart';

class AdminCreateEventScreen
    extends StatefulWidget {
  // final Function(Event) onEventCreated;

  const AdminCreateEventScreen({
    super.key,
    // required this.onEventCreated,
  });

  @override
  State<AdminCreateEventScreen>
  createState() =>
      _AdminCreateEventScreenState();
}

class _AdminCreateEventScreenState
    extends
        State<AdminCreateEventScreen> {
  final _titleController =
      TextEditingController();
  late DateTime _selectedDate;
  String _eventType = 'محاضرة';
  String _selectedCourse = '';
  final _timeController =
      TextEditingController();
  final _locationController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _timeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      setState(
        () => _selectedDate = picked,
      );
    }
  }

  void _publishEvent() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'أدخل عنوان الحدث',
          ),
        ),
      );
      return;
    }

    final event = Event(
      id: DateTime.now().toString(),
      title: _titleController.text,
      courseCode: _selectedCourse,
      type: _eventType,
      date: _selectedDate,
      time:
          _timeController
                  .text
                  .isNotEmpty
              ? _timeController.text
              : null,
      location:
          _locationController
                  .text
                  .isNotEmpty
              ? _locationController.text
              : null,
    );

    context
        .read<EventProvider>()
        .addEvent(event);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      const SnackBar(
        content: Text('تم بنجاح ✅'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courses =
        context
            .watch<CourseProvider>()
            .courses;
    if (_selectedCourse.isEmpty &&
        courses.isNotEmpty) {
      _selectedCourse =
          courses.first.code;
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(
            16.0,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              const Text(
                'أنشى حدث',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Event Type Selection
              const Text(
                'نوع الحدث',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap:
                          () => setState(
                            () =>
                                _eventType =
                                    'محاضرة',
                          ),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                              vertical:
                                  12,
                            ),
                        decoration: BoxDecoration(
                          color:
                              _eventType ==
                                      'محاضرة'
                                  ? Colors
                                      .blue
                                  : Colors
                                      .grey
                                      .shade200,
                          borderRadius:
                              BorderRadius.circular(
                                8,
                              ),
                        ),
                        child: Text(
                          'محاضرة',
                          textAlign:
                              TextAlign
                                  .center,
                          style: TextStyle(
                            color:
                                _eventType ==
                                        'محاضرة'
                                    ? Colors.white
                                    : Colors.grey,
                            fontWeight:
                                FontWeight
                                    .w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap:
                          () => setState(
                            () =>
                                _eventType =
                                    'أختبار',
                          ),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                              vertical:
                                  12,
                            ),
                        decoration: BoxDecoration(
                          color:
                              _eventType ==
                                      'أختبار'
                                  ? Colors
                                      .blue
                                  : Colors
                                      .grey
                                      .shade200,
                          borderRadius:
                              BorderRadius.circular(
                                8,
                              ),
                        ),
                        child: Text(
                          'أختبار',
                          textAlign:
                              TextAlign
                                  .center,
                          style: TextStyle(
                            color:
                                _eventType ==
                                        'أختبار'
                                    ? Colors.white
                                    : Colors.grey,
                            fontWeight:
                                FontWeight
                                    .w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 24,
              ),

              // Event Title
              const Text(
                'عنوان الحدث',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller:
                    _titleController,
                decoration: InputDecoration(
                  hintText:
                      'أدخل عنوان الحدث',
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                          8,
                        ),
                  ),
                ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Course Selection
              const Text(
                'المادة',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<
                String
              >(
                value:
                    courses.isNotEmpty
                        ? _selectedCourse
                        : null,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                          8,
                        ),
                  ),
                ),
                items:
                    courses.map((
                      course,
                    ) {
                      return DropdownMenuItem(
                        value:
                            course.code,
                        child: Text(
                          course.code,
                        ),
                      );
                    }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(
                      () =>
                          _selectedCourse =
                              value,
                    );
                  }
                },
              ),

              const SizedBox(
                height: 24,
              ),

              // Date Selection
              const Text(
                'التاريخ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          Colors
                              .grey
                              .shade300,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                          8,
                        ),
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                    children: [
                      Text(
                        DateFormat(
                          'MMM dd, yyyy',
                        ).format(
                          _selectedDate,
                        ),
                        style:
                            const TextStyle(
                              fontSize:
                                  14,
                            ),
                      ),
                      const Icon(
                        Icons
                            .calendar_today,
                        color:
                            Colors.blue,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Time (Optional)
              const Text(
                'الوقت (إختياري)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  TimeOfDay? initialTime;
                  if (_timeController.text.isNotEmpty) {
                    try {
                      final timeParts = _timeController.text.split(':');
                      final hour = int.parse(timeParts[0]);
                      final minute = int.parse(timeParts[1].split(' ')[0]);
                      final isPM = _timeController.text.toUpperCase().contains('PM');
                      initialTime = TimeOfDay(
                        hour: isPM && hour != 12 ? hour + 12 : (hour == 12 && !isPM ? 0 : hour),
                        minute: minute,
                      );
                    } catch (e) {
                      initialTime = TimeOfDay.now();
                    }
                  } else {
                    initialTime = TimeOfDay.now();
                  }
                  
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: initialTime,
                  );
                  if (picked != null) {
                    setState(() {
                      final hour = picked.hour > 12 ? picked.hour - 12 : (picked.hour == 0 ? 12 : picked.hour);
                      final minute = picked.minute.toString().padLeft(2, '0');
                      final period = picked.hour >= 12 ? 'PM' : 'AM';
                      _timeController.text = '$hour:$minute $period';
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _timeController.text.isEmpty ? 'اختر الوقت' : _timeController.text,
                        style: TextStyle(
                          fontSize: 14,
                          color: _timeController.text.isEmpty ? Colors.grey : Colors.black,
                        ),
                      ),
                      const Icon(Icons.access_time, color: Colors.blue),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Location (Optional)
              const Text(
                'المكان (إختياري)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller:
                    _locationController,
                decoration: InputDecoration(
                  hintText:
                      'القاعة 301',
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                          8,
                        ),
                  ),
                  prefixIcon: const Icon(
                    Icons.location_on,
                  ),
                ),
              ),
              const SizedBox(
                height: 32,
              ),

              // Publish Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed:
                      _publishEvent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                            8,
                          ),
                    ),
                  ),
                  child: const Text(
                    'أنشر الحدث',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight
                              .w600,
                      color:
                          Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 12,
              ),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    _titleController
                        .clear();
                    _timeController
                        .clear();
                    _locationController
                        .clear();
                  },
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                            8,
                          ),
                    ),
                  ),
                  child: const Text(
                    'إلغاء',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
