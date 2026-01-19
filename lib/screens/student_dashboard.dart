import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/courses_provider.dart';
import '../models/course.dart';
import '../models/event.dart';
import 'courses_screen.dart';
import 'profile_screen.dart';
import '../utils/event_style.dart';

class StudentDashboard
    extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard>
  createState() =>
      _StudentDashboardState();
}

class _StudentDashboardState
    extends State<StudentDashboard> {
  late DateTime _selectedDate;
  late DateTime _focusedDate;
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
  }

  @override
  Widget build(BuildContext context) {
    final authProvider =
        context.watch<AuthProvider>();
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
            return const CoursesScreen();
          } else {
            return const ProfileScreen();
          }
        },
      ),
      bottomNavigationBar:
          BottomNavigationBar(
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
                label: 'المواد',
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
    final courses =
        context
            .watch<CourseProvider>()
            .courses;

    // Get list of subscribed course codes
    final subscribedCourseCodes =
        courses
            .where(
              (course) =>
                  course.isSubscribed,
            )
            .map(
              (course) => course.code,
            )
            .toSet();

    // Filter events to only show events for subscribed courses
    final filteredEvents =
        events
            .where(
              (event) =>
                  subscribedCourseCodes
                      .contains(
                        event
                            .courseCode,
                      ),
            )
            .toList();

    final todayEvents =
        filteredEvents
            .where(
              (event) => isSameDay(
                event.date,
                _selectedDate,
              ),
            )
            .toList();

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
                        'مرحبًا, ${authProvider.userName}',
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
                child: TableCalendar<
                  Event
                >(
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
                    return filteredEvents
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
                  calendarBuilders:
                      CalendarBuilders<
                        Event
                      >(
                        markerBuilder: (
                          context,
                          day,
                          dayEvents,
                        ) {
                          return buildCalendarEventMarkers(
                            context,
                            dayEvents,
                          );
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
                        BoxDecoration(
                          color:
                              Colors
                                  .blue,
                          shape:
                              BoxShape
                                  .circle,
                        ),
                    outsideTextStyle:
                        const TextStyle(
                          color:
                              Colors
                                  .grey,
                        ),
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
              // Text(
              //       "جدول اليوم",
              //   style: Theme.of(context).textTheme.titleLarge,
              // ),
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
                    filteredEvents
                        .where((e) {
                          final eventDate =
                              DateTime(
                                e
                                    .date
                                    .year,
                                e
                                    .date
                                    .month,
                                e
                                    .date
                                    .day,
                              );
                          final selectedDate = DateTime(
                            _selectedDate
                                .year,
                            _selectedDate
                                .month,
                            _selectedDate
                                .day,
                          );
                          return eventDate
                              .isAfter(
                                selectedDate,
                              );
                        })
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
                event
                        .courseCode
                        .isNotEmpty
                    ? event.courseCode
                        .substring(0, 1)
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
                        overflow:
                            TextOverflow
                                .ellipsis,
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
                        overflow:
                            TextOverflow
                                .ellipsis,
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
