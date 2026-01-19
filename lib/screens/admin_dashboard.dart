import 'package:campus_sync_app/providers/courses_provider.dart';
import 'package:campus_sync_app/providers/event_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';
import '../models/event.dart';
import '../models/course.dart';
import 'admin_create_event.dart';
import 'profile_screen.dart';
import 'package:campus_sync_app/screens/admin_add_course_screen.dart';
import '../utils/event_style.dart';

class AdminDashboard
    extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState
    extends State<AdminDashboard> {
  late DateTime _selectedDate;
  late DateTime _focusedDate;
  // List<Event> _events = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _focusedDate = DateTime.now();
    WidgetsBinding.instance
        .addPostFrameCallback((_) {
          final auth =
              context
                  .read<AuthProvider>();
          context
              .read<CourseProvider>()
              .loadCourses(auth.userId);
          context
              .read<EventProvider>()
              .loadEvents();
        });
    // WidgetsBinding.instance
    //     .addPostFrameCallback((_) {
    //       context
    //           .read<EventProvider>()
    //           .loadEvents();
    //     });
  //   Future.microtask(() {
  //   Provider.of<EventProvider>(context, listen: false).loadEvents();
  // });
    // _events = [];
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return Scaffold(
      body: Builder(
        builder: (context) {
          if (_currentIndex == 0) {
            return _buildDashboard(
              context,
              authProvider,
            );
          } else if (_currentIndex ==
              1) {
            return _buildAddCourse(
              context,
            );
          } else if (_currentIndex ==
              2) {
            return _buildAddEvent(
              context,
            );
          } else {
            return const ProfileScreen();
          }
        },
      ),
      bottomNavigationBar:
          BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            selectedItemColor:
                Colors.blue,
            unselectedItemColor:
                Colors.grey,
            currentIndex: _currentIndex,
            onTap:
                (index) => setState(
                  () =>
                      _currentIndex =
                          index,
                ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'الرئيسية',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.book),
                label: 'إضافة مواد',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.event),
                label: 'إضافة أحداث',
              ),
              BottomNavigationBarItem(
                icon: Icon(
                  Icons.person,
                ),
                label: 'الملف الشخصي',
              ),
            ],
          ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    AuthProvider authProvider,
  ) {
    final events =
        context
            .watch<EventProvider>()
            .events;
    
    final todayEvents = events
        .where((event) => isSameDay(event.date, _selectedDate))
        .toList();

    // print('🔥 Total events: ${events.length}');
    // print('🔥 Selected date: $_selectedDate');
    // print('🔥 Today events count: ${todayEvents.length}');
    // print('🔥 Event dates: ${events.map((e) => e.date).toList()}');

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
              // Header
              Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        'مرحبا, ${authProvider.userName}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                      const Text(
                        "ها هو جدولك لليوم",
                        style: TextStyle(
                          fontSize: 14,
                          color:
                              Colors
                                  .grey,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons
                          .notifications,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(
                height: 24,
              ),

              // Calendar
              Card(
                elevation: 2,
                child: TableCalendar<Event>(
                  firstDay:
                      DateTime.utc(
                        2025,
                        1,
                        1,
                      ),
                  lastDay: DateTime.utc(
                    2026,
                    12,
                    31,
                  ),
                  focusedDay:
                      _focusedDate,

                  selectedDayPredicate:
                      (
                        day,
                      ) => isSameDay(
                        _selectedDate,
                        day,
                      ),

                  eventLoader: (day) {
                    return events
                        .where(
                          (
                            event,
                          ) => isSameDay(
                            event.date,
                            day,
                          ),
                        )
                        .toList();
                  },

                  onDaySelected: (
                    selectedDay,
                    focusedDay,
                  ) {
                    setState(() {
                      _selectedDate =
                          selectedDay;
                      _focusedDate =
                          focusedDay;
                    });
                  },

                  calendarBuilders: CalendarBuilders<Event>(
                    markerBuilder: (context, day, dayEvents) {
                      return buildCalendarEventMarkers(context, dayEvents);
                    },
                  ),

                  calendarStyle: CalendarStyle(
                    todayDecoration:
                        BoxDecoration(
                          color:
                              Colors
                                  .blue
                                  .shade300,
                          shape:
                              BoxShape
                                  .circle,
                        ),
                    selectedDecoration:
                        const BoxDecoration(
                          color:
                              Colors
                                  .blue,
                          shape:
                              BoxShape
                                  .circle,
                        ),
                    outsideTextStyle: const TextStyle(color: Colors.grey),
                  ),

                  headerStyle:
                      const HeaderStyle(
                        formatButtonVisible:
                            false,
                        titleCentered:
                            true,
                      ),
                ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Today's Schedule
              Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                children: [
                  Text(
                    "جدول اليوم",
                    style:
                        Theme.of(
                              context,
                            )
                            .textTheme
                            .titleLarge,
                  ),
                  Text(
                    '${todayEvents.length} أحداث اليوم',
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          Colors
                              .grey
                              .shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 12,
              ),
              if (todayEvents.isEmpty)
                Container(
                  padding:
                      const EdgeInsets.all(
                        24,
                      ),
                  decoration: BoxDecoration(
                    color:
                        Colors
                            .grey
                            .shade100,
                    borderRadius:
                        BorderRadius.circular(
                          8,
                        ),
                  ),
                  child: const Center(
                    child: Text(
                      'لا يوجد أحداث لليوم',
                      style: TextStyle(
                        color:
                            Colors.grey,
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children:
                      todayEvents.map((
                        event,
                      ) {
                        return _buildEventCard(
                          event,
                        );
                      }).toList(),
                ),
              const SizedBox(
                height: 24,
              ),

              // Upcoming Events
              Text(
                'أحداث قادمة',
                style:
                    Theme.of(context)
                        .textTheme
                        .titleLarge,
              ),
              const SizedBox(
                height: 12,
              ),
              Column(
                children:
                    events
                        .where(
                          (e) {
                            // Compare dates ignoring time component
                            final eventDate = DateTime(e.date.year, e.date.month, e.date.day);
                            final selectedDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
                            return eventDate.isAfter(selectedDate);
                          },
                        )
                        .take(3)
                        .map((event) {
                          return _buildEventCard(
                            event,
                          );
                        })
                        .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddEvent(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إنشاء حدث',
        ),
        elevation: 0,
      ),
      body:
          const AdminCreateEventScreen(),
    );
  }

  Widget _buildEventCard(Event event) {
    final color = _getCourseColor(
      event.courseCode,
    );
    return Container(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        borderRadius:
            BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(
                0.2,
              ),
              borderRadius:
                  BorderRadius.circular(
                    8,
                  ),
            ),
            child: Center(
              child: Text(
                event.courseCode.isNotEmpty
                    ? event.courseCode.substring(0, 1)
                    : 'E',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                            horizontal:
                                8,
                            vertical: 4,
                          ),
                      decoration: BoxDecoration(
                        color: color
                            .withOpacity(
                              0.1,
                            ),
                        borderRadius:
                            BorderRadius.circular(
                              4,
                            ),
                      ),
                      child: Text(
                        event
                            .courseCode,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              FontWeight
                                  .w600,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Text(
                      event.type,
                      style:
                          const TextStyle(
                            fontSize:
                                12,
                            color:
                                Colors
                                    .grey,
                          ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  event.title,
                  style:
                      const TextStyle(
                        fontSize: 14,
                        fontWeight:
                            FontWeight
                                .w600,
                      ),
                ),
                const SizedBox(
                  height: 4,
                ),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color:
                          Colors
                              .grey
                              .shade600,
                    ),
                    const SizedBox(
                      width: 4,
                    ),
                    Flexible(
                      child: Text(
                        event.time ??
                            'TBD',
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              Colors
                                  .grey
                                  .shade600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(
                      width: 12,
                    ),
                    Icon(
                      Icons.location_on,
                      size: 14,
                      color:
                          Colors
                              .grey
                              .shade600,
                    ),
                    const SizedBox(
                      width: 4,
                    ),
                    Flexible(
                      child: Text(
                        event.location ??
                            'TBD',
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              Colors
                                  .grey
                                  .shade600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18),
                    color: Colors.blue,
                    onPressed: () => _showEditEventDialog(context, event),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 18),
                    color: Colors.red,
                    onPressed: () => _showDeleteEventDialog(context, event),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              Text(
                DateFormat(
                  'MMM',
                ).format(event.date),
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              Text(
                event.date.day
                    .toString(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditEventDialog(BuildContext context, Event event) {
    final titleController = TextEditingController(text: event.title);
    final timeController = TextEditingController(text: event.time ?? '');
    final locationController = TextEditingController(text: event.location ?? '');
    DateTime selectedDate = event.date;
    String selectedCourse = event.courseCode;
    String eventType = event.type;
    TimeOfDay? selectedTime;

    // Parse existing time if available
    if (event.time != null && event.time!.isNotEmpty) {
      try {
        final timeParts = event.time!.split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1].split(' ')[0]);
        final isPM = event.time!.toUpperCase().contains('PM');
        selectedTime = TimeOfDay(
          hour: isPM && hour != 12 ? hour + 12 : (hour == 12 && !isPM ? 0 : hour),
          minute: minute,
        );
      } catch (e) {
        // If parsing fails, leave as null
      }
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final courses = context.watch<CourseProvider>().courses;
            
            return AlertDialog(
              title: const Text('تعديل الحدث'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Event Type
                    const Text('نوع الحدث', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setDialogState(() => eventType = 'محاضرة'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: eventType == 'محاضرة' ? Colors.blue : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'محاضرة',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: eventType == 'محاضرة' ? Colors.white : Colors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setDialogState(() => eventType = 'أختبار'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: eventType == 'أختبار' ? Colors.blue : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'أختبار',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: eventType == 'أختبار' ? Colors.white : Colors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Title
                    const Text('عنوان الحدث', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        hintText: 'أدخل عنوان الحدث',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Course Selection
                    const Text('المادة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: courses.isNotEmpty && courses.any((c) => c.code == selectedCourse) 
                          ? selectedCourse 
                          : (courses.isNotEmpty ? courses.first.code : null),
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                      items: courses.map((course) {
                        return DropdownMenuItem(
                          value: course.code,
                          child: Text(course.code),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedCourse = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date Selection
                    const Text('التاريخ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2027),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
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
                              DateFormat('MMM dd, yyyy').format(selectedDate),
                              style: const TextStyle(fontSize: 14),
                            ),
                            const Icon(Icons.calendar_today, color: Colors.blue),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Time Selection
                    const Text('الوقت (إختياري)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime ?? TimeOfDay.now(),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            selectedTime = picked;
                            final hour = picked.hour > 12 ? picked.hour - 12 : (picked.hour == 0 ? 12 : picked.hour);
                            final minute = picked.minute.toString().padLeft(2, '0');
                            final period = picked.hour >= 12 ? 'PM' : 'AM';
                            timeController.text = '$hour:$minute $period';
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
                              timeController.text.isEmpty 
                                  ? 'اختر الوقت' 
                                  : timeController.text,
                              style: TextStyle(
                                fontSize: 14,
                                color: timeController.text.isEmpty ? Colors.grey : Colors.black,
                              ),
                            ),
                            const Icon(Icons.access_time, color: Colors.blue),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Location
                    const Text('المكان (إختياري)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(
                        hintText: 'القاعة 301',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                TextButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('أدخل عنوان الحدث')),
                      );
                      return;
                    }

                    final eventProvider = context.read<EventProvider>();
                    await eventProvider.updateEvent(event.id, {
                      'title': titleController.text.trim(),
                      'courseCode': selectedCourse,
                      'type': eventType,
                      'date': Timestamp.fromDate(selectedDate),
                      'time': timeController.text.trim().isEmpty ? null : timeController.text.trim(),
                      'location': locationController.text.trim().isEmpty ? null : locationController.text.trim(),
                    });
                    
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحديث الحدث'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteEventDialog(BuildContext context, Event event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الحدث'),
        content: Text('هل أنت متأكد من حذف "${event.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<EventProvider>().deleteEvent(event.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حذف الحدث'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddCourse(
    BuildContext context,
  ) {
    return const AdminAddCourseScreen();
  }

  Color _getCourseColor(
    String courseCode,
  ) {
    final courses =
        context
            .read<CourseProvider>()
            .courses;
    
    // Return a default color if courses list is empty
    if (courses.isEmpty) {
      return Colors.blue;
    }
    
    try {
      final course = courses.firstWhere(
        (c) => c.code == courseCode,
        orElse: () => courses.first,
      );
      return Color(
        int.parse(
          course.color.replaceFirst(
            '#',
            '0xff',
          ),
        ),
      );
    } catch (e) {
      // Fallback to default color if parsing fails
      return Colors.blue;
    }
  }
}
