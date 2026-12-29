import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:util/util.dart';

/// Formats [range] as times, adding a date only where it differs from [day].
String formatOverlapTime(CustomDateTimeRange range, {required DateTime day}) {
  String format(DateTime time, DateTime reference) {
    final timeFormat = DateFormat.jm();
    if (DateUtils.isSameDay(time, reference)) return timeFormat.format(time);
    return '${DateFormat('d MMM').format(time)}, ${timeFormat.format(time)}';
  }

  return '${format(range.start, day)} – ${format(range.end, range.start)}';
}
