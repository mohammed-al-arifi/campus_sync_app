import 'package:flutter/material.dart';
import '../models/event.dart';

bool isExamType(String type) {
  final t = type.trim().toLowerCase();
  return t.contains('exam') ||
      t.contains('اختبار') ||
      t.contains('أختبار') ||
      t.contains('امتحان') ||
      t.contains('امتح');
}

Color lectureMarkerColor(BuildContext context) {
  final brightness = Theme.of(context).brightness;
  return brightness == Brightness.dark ? Colors.white : Colors.black87;
}

Color markerColorForEvent(BuildContext context, Event event) {
  return isExamType(event.type) ? Colors.red : lectureMarkerColor(context);
}

/// Builds **one dot per event** (preserves "how many events" by dots).
Widget? buildCalendarEventMarkers(
  BuildContext context,
  List<Event> dayEvents, {
  int maxDots = 4,
}) {
  if (dayEvents.isEmpty) return null;

  final dots = dayEvents.take(maxDots).map((e) {
    final color = markerColorForEvent(context, e);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }).toList();

  return Align(
    alignment: Alignment.bottomCenter,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: dots,
      ),
    ),
  );
}

